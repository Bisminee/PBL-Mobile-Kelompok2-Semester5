"""
Sera-Z - M6.4: evaluasi pencocokan jenis pakaian dengan model dan preprocessing aplikasi.

Script ini menguji berkas TFLite yang benar-benar dipasang di aplikasi
(`assets/models/yolo11n_cls.tflite` + `assets/models/labels.txt`) pada foto
nyata, memakai preprocessing yang meniru `preprocessForModel` di
`lib/services/garment_classifier.dart`:

1. Decode foto lalu terapkan rotasi EXIF (`img.bakeOrientation`).
2. Resize sisi pendek ke 224 dengan nearest neighbor (bawaan `img.copyResize`).
3. Center crop 224 x 224.
4. Nilai piksel 0..1, susunan NCHW (R, lalu G, lalu B).

Struktur folder foto uji (nama folder = label model yang benar):

    ml/data/raw/field_8kelas/
      topwear/      kaos, kemeja, atasan, sweater
      bottomwear/   celana, rok, legging
      one_piece/    dress, jumpsuit, romper (folder "one piece" juga diterima)
      outerwear/    jaket, blazer, mantel
      footwear/     sepatu, sandal
      accessories/  topi, ikat pinggang, jam
      bag/          tas
      other/        objek bukan pakaian (meja, laptop, tangan, dinding)

Folder kelas yang kosong atau tidak ada dilewati. Foto tidak di-commit
(`ml/data/` diabaikan Git).

Cara pakai:
    ml/.venv/Scripts/python.exe ml/scripts/15_eval_pencocokan_jenis.py
    ml/.venv/Scripts/python.exe ml/scripts/15_eval_pencocokan_jenis.py --field D:/foto_uji

Output di ml/reports/:
    m6_4_pencocokan_jenis_summary.json
    m6_4_pencocokan_jenis_report.txt
    m6_4_pencocokan_jenis_confusion_matrix.png
    m6_4_pencocokan_jenis_threshold_sweep.csv

Prasyarat: tensorflow (atau tensorflow-cpu), numpy, pillow, scikit-learn, matplotlib.
"""
from __future__ import annotations

import argparse
import csv
import json
import math
from datetime import date
from pathlib import Path

import numpy as np
from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parents[2]
REPORTS = ROOT / "ml" / "reports"
DEFAULT_MODEL = ROOT / "assets" / "models" / "yolo11n_cls.tflite"
DEFAULT_LABELS = ROOT / "assets" / "models" / "labels.txt"
DEFAULT_FIELD = ROOT / "ml" / "data" / "raw" / "field_8kelas"
PREFIX = "m6_4_pencocokan_jenis"

IMG_EXT = {".jpg", ".jpeg", ".png", ".webp"}
IMAGE_SIZE = 224  # modelImageSize di garment_classifier.dart
NOT_GARMENT = "other"  # isBukanPakaian() di garment_labels.dart

# Ambang dari lib/services/outfit_engine.dart.
RECOGNIZED_THRESHOLD = 0.70  # recognizedThreshold
CONFIDENT_THRESHOLD = 0.97  # confidentThreshold

# Ambang penerimaan M6.4 (dokumen pembagian tugas minggu 14, bagian 3.9).
MIN_ACCURACY = 0.80
MIN_MACRO_F1 = 0.75

FOLDER_ALIAS = {"one_piece": "one piece", "one-piece": "one piece", "onepiece": "one piece"}


def dart_round(x: float) -> int:
    """`double.round()` di Dart: setengah dibulatkan menjauhi nol (round() Python memakai banker's rounding)."""
    return int(math.floor(x + 0.5)) if x >= 0 else -int(math.floor(-x + 0.5))


def preprocess(path: Path) -> np.ndarray | None:
    """Tiruan `preprocessForModel`. Mengembalikan tensor [1, 3, 224, 224] float32, atau None bila gagal decode."""
    try:
        with Image.open(path) as im:
            im = ImageOps.exif_transpose(im).convert("RGB")
            src = np.asarray(im, dtype=np.uint8)
    except Exception:  # berkas rusak atau format tidak didukung
        return None

    src_h, src_w = src.shape[:2]
    scale = IMAGE_SIZE / min(src_w, src_h)
    w, h = dart_round(src_w * scale), dart_round(src_h * scale)

    # Nearest neighbor persis seperti copyResize: indeks sumber = (x * srcWidth) ~/ w.
    xs = (np.arange(w, dtype=np.int64) * src_w) // w
    ys = (np.arange(h, dtype=np.int64) * src_h) // h
    resized = src[ys[:, None], xs[None, :]]

    x0, y0 = (w - IMAGE_SIZE) // 2, (h - IMAGE_SIZE) // 2
    cropped = resized[y0 : y0 + IMAGE_SIZE, x0 : x0 + IMAGE_SIZE]

    chw = cropped.astype(np.float32).transpose(2, 0, 1) / 255.0
    return chw[None, ...]


def softmax_guard(probs: np.ndarray) -> np.ndarray:
    """Sama dengan predictInput: ubah ke softmax hanya bila output belum berjumlah 1."""
    if abs(float(probs.sum()) - 1.0) > 0.01:
        ex = np.exp(probs - probs.max())
        probs = ex / ex.sum()
    return probs


def read_labels(path: Path) -> list[str]:
    return [line.strip() for line in path.read_text(encoding="utf-8").splitlines() if line.strip()]


def collect_images(field: Path, labels: list[str]) -> list[tuple[Path, str]]:
    items: list[tuple[Path, str]] = []
    unknown: list[str] = []
    for folder in sorted(p for p in field.iterdir() if p.is_dir()):
        name = FOLDER_ALIAS.get(folder.name, folder.name)
        if name not in labels:
            unknown.append(folder.name)
            continue
        for f in sorted(folder.rglob("*")):
            if f.suffix.lower() in IMG_EXT:
                items.append((f, name))
    if unknown:
        print(f"Folder dilewati karena bukan label model: {', '.join(unknown)}")
    return items


def load_interpreter(model: Path):
    import tensorflow as tf

    interp = tf.lite.Interpreter(model_path=str(model))
    interp.allocate_tensors()
    inp = interp.get_input_details()[0]
    out = interp.get_output_details()[0]
    if list(inp["shape"]) != [1, 3, IMAGE_SIZE, IMAGE_SIZE]:
        raise SystemExit(f"Input model {list(inp['shape'])}, padahal aplikasi menyusun [1, 3, 224, 224].")
    return interp, inp, out


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--field", type=Path, default=DEFAULT_FIELD)
    ap.add_argument("--model", type=Path, default=DEFAULT_MODEL)
    ap.add_argument("--labels", type=Path, default=DEFAULT_LABELS)
    ap.add_argument("--topk", type=int, default=3, help="jumlah alternatif yang ditampilkan aplikasi")
    ap.add_argument("--out", type=Path, default=REPORTS)
    args = ap.parse_args()

    labels = read_labels(args.labels)
    if not args.field.is_dir():
        raise SystemExit(f"Folder foto uji tidak ditemukan: {args.field}")
    items = collect_images(args.field, labels)
    if not items:
        raise SystemExit("Tidak ada foto uji. Lihat struktur folder di docstring script ini.")

    interp, inp, out = load_interpreter(args.model)
    if int(out["shape"][-1]) != len(labels):
        raise SystemExit(f"Output model {out['shape'][-1]} tidak sama dengan jumlah label {len(labels)}.")

    rows = []
    for path, truth in items:
        x = preprocess(path)
        if x is None:
            print(f"Gagal decode, dilewati: {path}")
            continue
        interp.set_tensor(inp["index"], x)
        interp.invoke()
        probs = softmax_guard(interp.get_tensor(out["index"])[0].astype(np.float64))
        order = np.argsort(-probs)
        rows.append(
            {
                "file": str(path.relative_to(args.field)),
                "truth": truth,
                "pred": labels[order[0]],
                "conf": float(probs[order[0]]),
                "topk": [labels[i] for i in order[: args.topk]],
            }
        )

    report(rows, labels, args)


def report(rows: list[dict], labels: list[str], args) -> None:
    import matplotlib

    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    from sklearn.metrics import (
        ConfusionMatrixDisplay,
        accuracy_score,
        classification_report,
        confusion_matrix,
        f1_score,
    )

    args.out.mkdir(parents=True, exist_ok=True)
    y_true = [r["truth"] for r in rows]
    y_pred = [r["pred"] for r in rows]
    present = [l for l in labels if l in set(y_true)]

    acc = accuracy_score(y_true, y_pred)
    macro_f1 = f1_score(y_true, y_pred, labels=present, average="macro", zero_division=0)
    topk_acc = float(np.mean([r["truth"] in r["topk"] for r in rows]))

    # Perilaku ambang di aplikasi: di bawah recognizedThreshold muncul layar "Pakaian tidak terdeteksi".
    garments = [r for r in rows if r["truth"] != NOT_GARMENT]
    others = [r for r in rows if r["truth"] == NOT_GARMENT]

    def threshold_stats(t: float) -> dict:
        lolos = [r for r in garments if r["conf"] >= t]
        benar_lolos = [r for r in lolos if r["pred"] == r["truth"]]
        tolak_other = [r for r in others if r["pred"] == NOT_GARMENT or r["conf"] < t]
        return {
            "threshold": t,
            "pakaian_lolos_ambang": len(lolos) / len(garments) if garments else None,
            "akurasi_pakaian_yang_lolos": len(benar_lolos) / len(lolos) if lolos else None,
            "pakaian_salah_tapi_yakin": len(lolos) - len(benar_lolos),
            "bukan_pakaian_tertolak": len(tolak_other) / len(others) if others else None,
        }

    at_app = threshold_stats(RECOGNIZED_THRESHOLD)
    sweep = [threshold_stats(round(t, 2)) for t in np.arange(0.50, 0.96, 0.05)]

    summary = {
        "task": "M6.4 pencocokan jenis pakaian",
        "generated": date.today().isoformat(),
        "script": "ml/scripts/15_eval_pencocokan_jenis.py",
        "model": str(args.model.relative_to(ROOT)) if args.model.is_relative_to(ROOT) else str(args.model),
        "labels": labels,
        "preprocessing": "tiruan preprocessForModel: EXIF, resize sisi pendek 224 nearest, center crop, 0..1, NCHW",
        "n_foto": len(rows),
        "n_per_kelas": {l: y_true.count(l) for l in present},
        "accuracy": acc,
        "macro_f1": macro_f1,
        f"top{args.topk}_accuracy": topk_acc,
        "ambang_aplikasi": at_app,
        "ambang_penerimaan": {"accuracy": MIN_ACCURACY, "macro_f1": MIN_MACRO_F1},
        "lulus": bool(acc >= MIN_ACCURACY and macro_f1 >= MIN_MACRO_F1),
        "salah_prediksi": [
            {k: r[k] for k in ("file", "truth", "pred", "conf")} for r in rows if r["pred"] != r["truth"]
        ],
    }

    (args.out / f"{PREFIX}_summary.json").write_text(json.dumps(summary, indent=2, ensure_ascii=False), encoding="utf-8")

    text = classification_report(y_true, y_pred, labels=present, digits=4, zero_division=0)
    lines = [
        f"M6.4 pencocokan jenis pakaian - {summary['generated']}",
        f"Model: {summary['model']}",
        f"Foto: {len(rows)}",
        "",
        text,
        f"Accuracy           : {acc:.4f} (minimal {MIN_ACCURACY})",
        f"Macro F1           : {macro_f1:.4f} (minimal {MIN_MACRO_F1})",
        f"Top-{args.topk} accuracy     : {topk_acc:.4f}",
        f"Status             : {'LULUS' if summary['lulus'] else 'BELUM LULUS'}",
        "",
        f"Ambang aplikasi {RECOGNIZED_THRESHOLD:.2f}:",
        *(f"  {k}: {v}" for k, v in at_app.items() if k != "threshold"),
    ]
    (args.out / f"{PREFIX}_report.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")

    with open(args.out / f"{PREFIX}_threshold_sweep.csv", "w", newline="", encoding="utf-8") as fh:
        writer = csv.DictWriter(fh, fieldnames=list(sweep[0].keys()))
        writer.writeheader()
        writer.writerows(sweep)

    cm = confusion_matrix(y_true, y_pred, labels=labels)
    fig, ax = plt.subplots(figsize=(8, 8))
    ConfusionMatrixDisplay(cm, display_labels=labels).plot(ax=ax, xticks_rotation=45, cmap="Blues", colorbar=False)
    ax.set_title("M6.4 - confusion matrix (preprocessing aplikasi)")
    fig.tight_layout()
    fig.savefig(args.out / f"{PREFIX}_confusion_matrix.png", dpi=120)

    print("\n".join(lines))
    print(f"\nLaporan tersimpan di {args.out}")


if __name__ == "__main__":
    main()
