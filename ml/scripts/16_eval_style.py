"""Evaluasi baseline lookup style (M6.5b) pada label usage Fashion Product Images.

Sumber label: Fashion Product Images (Small), Param Aggarwal, Kaggle, MIT.
Berkas `ml/reports/style_usage_sample.csv` hanya berisi metadata produk, tanpa
gambar. Label `usage` adalah proksi gaya, bukan ground truth style.

Jalankan: python ml/scripts/16_eval_style.py
"""

import csv
import json
import sqlite3
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DB_PATH = ROOT / "assets" / "db" / "fashion_app.db"
SAMPLE_PATH = ROOT / "ml" / "reports" / "style_usage_sample.csv"
METRICS_PATH = ROOT / "ml" / "reports" / "style_baseline_metrics.json"
REPORT_PATH = ROOT / "ml" / "reports" / "style-baseline.md"

# Proksi label: usage -> 9 label style aplikasi.
USAGE_TO_STYLE = {
    "Casual": "casual",
    "Sports": "sporty",
    "Formal": "commuter",
    "Smart Casual": "preppy",
    "Party": "elegant",
}

# articleType Kaggle -> garment_type di ml_style.
TYPE_MAP = {
    "Tshirts": "t_shirt",
    "Shirts": "shirt",
    "Tops": "top",
    "Tunics": "top",
    "Camisoles": "top",
    "Blazers": "blazer",
    "Jackets": "outwear",
    "Shrug": "outwear",
    "Waistcoat": "outwear",
    "Sweaters": "longsleeve",
    "Sweatshirts": "hoodie",
    "Jeans": "pants",
    "Trousers": "pants",
    "Track Pants": "pants",
    "Lounge Pants": "pants",
    "Leggings": "pants",
    "Capris": "pants",
    "Shorts": "shorts",
    "Lounge Shorts": "shorts",
    "Skirts": "skirt",
    "Dresses": "dress",
    "Nightdress": "dress",
    "Baby Dolls": "dress",
    "Boxers": "undershirt",
    "Briefs": "undershirt",
    "Innerwear Vests": "undershirt",
    "Bra": "undershirt",
    "Trunk": "undershirt",
}

# baseColour Kaggle -> 16 keluarga warna internal.
COLOR_MAP = {
    "Black": "black",
    "Charcoal": "black",
    "Grey": "gray",
    "Grey Melange": "gray",
    "Steel": "gray",
    "Silver": "gray",
    "Metallic": "gray",
    "White": "white",
    "Off White": "white",
    "Cream": "cream",
    "Beige": "cream",
    "Khaki": "cream",
    "Tan": "cream",
    "Nude": "cream",
    "Brown": "brown",
    "Coffee Brown": "brown",
    "Rust": "brown",
    "Copper": "brown",
    "Bronze": "brown",
    "Gold": "brown",
    "Red": "red",
    "Burgundy": "red",
    "Maroon": "maroon",
    "Pink": "pink",
    "Rose": "pink",
    "Peach": "pink",
    "Magenta": "pink",
    "Lavender": "purple",
    "Mauve": "purple",
    "Purple": "purple",
    "Orange": "orange",
    "Yellow": "yellow",
    "Mustard": "yellow",
    "Green": "green",
    "Lime Green": "green",
    "Olive": "olive",
    "Teal": "teal",
    "Turquoise Blue": "teal",
    "Blue": "blue",
    "Navy Blue": "navy",
    "Multi": "other",
}

# 16 keluarga -> 14 warna tabel ML, sama dengan databaseFamilyForColor di Dart.
DB_COLOR = {
    "black": "black",
    "white": "white",
    "gray": "gray",
    "cream": "beige",
    "brown": "brown",
    "red": "red",
    "maroon": "red",
    "pink": "pink",
    "orange": "orange",
    "yellow": "yellow",
    "green": "green",
    "olive": "green",
    "teal": "blue",
    "blue": "blue",
    "navy": "blue",
    "purple": "purple",
    "other": "other",
}

GENDER_MAP = {"Men": "male", "Women": "female", "Unisex": "unisex"}


def load_lookup():
    with sqlite3.connect(DB_PATH) as conn:
        rows = conn.execute(
            "SELECT garment_type, color_family, gender, age_group, style, prob "
            "FROM ml_style ORDER BY prob DESC"
        ).fetchall()

    lookup = defaultdict(list)
    for garment_type, color, gender, age, style, _ in rows:
        lookup[(garment_type, color, gender, age)].append(style)
    return lookup


def evaluate(lookup):
    with SAMPLE_PATH.open(encoding="utf-8") as handle:
        sample = list(csv.DictReader(handle))

    skipped = Counter()
    valid = []
    for row in sample:
        expected = USAGE_TO_STYLE.get(row["usage"])
        if expected is None:
            skipped["usage"] += 1
            continue

        jenis = TYPE_MAP.get(row["articleType"])
        if jenis is None:
            skipped["articleType"] += 1
            continue

        warna = COLOR_MAP.get(row["baseColour"])
        if warna is None:
            skipped["baseColour"] += 1
            continue

        gender = GENDER_MAP.get(row["gender"])
        if gender is None:
            skipped["anak"] += 1
            continue

        preds = lookup.get((jenis, DB_COLOR[warna], gender, "adult"), [])
        if not preds:
            skipped["tanpa_baris"] += 1
            continue

        valid.append((expected, preds[:3]))

    if not valid:
        raise SystemExit("Tidak ada baris yang bisa dievaluasi")

    expected = [item[0] for item in valid]
    top1 = [item[1][0] for item in valid]
    top3_hit = sum(1 for label, preds in valid if label in preds)

    labels = sorted(set(expected))
    per_class = {}
    for label in labels:
        tp = sum(1 for e, p in zip(expected, top1) if e == label and p == label)
        fp = sum(1 for e, p in zip(expected, top1) if e != label and p == label)
        fn = sum(1 for e, p in zip(expected, top1) if e == label and p != label)
        precision = tp / (tp + fp) if tp + fp else 0.0
        recall = tp / (tp + fn) if tp + fn else 0.0
        f1 = (
            2 * precision * recall / (precision + recall)
            if precision + recall
            else 0.0
        )
        per_class[label] = {
            "support": tp + fn,
            "precision": round(precision, 4),
            "recall": round(recall, 4),
            "f1": round(f1, 4),
        }

    confusion = defaultdict(Counter)
    for e, p in zip(expected, top1):
        confusion[e][p] += 1

    macro_f1 = sum(item["f1"] for item in per_class.values()) / len(per_class)
    return {
        "sample_rows": len(sample),
        "used_rows": len(valid),
        "skipped": dict(skipped),
        "top1": round(sum(1 for e, p in zip(expected, top1) if e == p) / len(valid), 4),
        "top3": round(top3_hit / len(valid), 4),
        "macro_f1": round(macro_f1, 4),
        "per_class": per_class,
        "confusion": {key: dict(value) for key, value in confusion.items()},
    }


def write_outputs(result):
    payload = {
        "task": "M6.5b baseline style lookup",
        "source": {
            "dataset": "Fashion Product Images (Small)",
            "url": "https://www.kaggle.com/datasets/paramaggarwal/fashion-product-images-small",
            "license": "MIT",
            "label": "usage sebagai proksi style",
        },
        "mapping": USAGE_TO_STYLE,
        "result": result,
    }
    METRICS_PATH.write_text(
        json.dumps(payload, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )

    labels = sorted(result["per_class"])
    matrix_labels = sorted(
        set(labels)
        | {
            pred
            for row in result["confusion"].values()
            for pred in row
        }
    )
    per_class_rows = "\n".join(
        f"| {label} | {item['support']} | {item['precision']:.3f} | "
        f"{item['recall']:.3f} | {item['f1']:.3f} |"
        for label, item in result["per_class"].items()
    )
    confusion_rows = "\n".join(
        f"| {actual} | "
        + " | ".join(
            str(result["confusion"].get(actual, {}).get(pred, 0))
            for pred in matrix_labels
        )
        + " |"
        for actual in labels
    )
    header = "| aktual \\ prediksi | " + " | ".join(matrix_labels) + " |"
    separator = "|---|" + "---|" * len(matrix_labels)
    skipped_text = ", ".join(
        f"{count} {reason}" for reason, count in result["skipped"].items()
    )

    report = f"""# Baseline Style (M6.5b)

Diperbarui: 13 Desember 2026
PIC: Abim Mustawa
Status: baseline proksi selesai, belum ada ground truth style

Lookup di aplikasi sudah memetakan 16 keluarga warna ke 14 warna tabel ML
(`databaseFamilyForColor`). Evaluasi ini mengukur kualitas tabel `ml_style`,
bukan integrasi query.

## 1. Sumber dan cakupan

- Sumber: Fashion Product Images (Small), Param Aggarwal, Kaggle, lisensi MIT.
  <https://www.kaggle.com/datasets/paramaggarwal/fashion-product-images-small>
- Data yang dipakai: metadata produk saja, tanpa gambar.
  `ml/reports/style_usage_sample.csv` berisi {result['sample_rows']} baris apparel.
- Sampel tidak acak: 300 baris pertama untuk Casual, Sports, dan Formal, serta
  seluruh baris Smart Casual dan Party yang tersedia.
- Label: kolom `usage` sebagai proksi style, bukan label style visual.
- Pemetaan: `casual`, `sporty`, `commuter`, `preppy`, `elegant`.
- Baris yang dipakai: {result['used_rows']}. Dilewati: {skipped_text}.
- Metode: lookup `ml_style` top-1 dan top-3, gender dan usia mengikuti aplikasi
  (`adult`). Anak dilewati karena aplikasi selalu memakai `adult`.

## 2. Hasil

| Metrik | Nilai |
|---|---:|
| Top-1 accuracy | {result['top1']:.3f} |
| Top-3 hit rate | {result['top3']:.3f} |
| Macro F1 | {result['macro_f1']:.3f} |

Macro F1 dihitung hanya dari style yang memiliki support aktual.

| Style | Support | Precision | Recall | F1 |
|---|---:|---:|---:|---:|
{per_class_rows}

## 3. Confusion matrix top-1

Matriks ini menampilkan semua label yang muncul sebagai prediksi, termasuk
style yang tidak memiliki support aktual.

{header}
{separator}
{confusion_rows}

## 4. Kesimpulan

Lookup `ml_style` belum terbukti akurat untuk label gaya. Top-1 hanya
{result['top1']:.3f} dan macro F1 {result['macro_f1']:.3f}. Top-3
{result['top3']:.3f} menunjukkan sebagian sinyal masih tertangkap, tetapi belum
layak diklaim sebagai klasifikasi style yang selesai.

Angka ini bukan bukti final karena:

1. `usage` adalah tujuan pemakaian, bukan style visual.
2. Hanya 5 dari 9 style terwakili. `streetwear`, `vintage`, `minimalist`, dan
   `feminine` tidak punya label pembanding.
3. Pemetaan jenis, warna, dan `usage` ke 9 label style bersifat manual.
4. Tabel `ml_style` tidak punya provenance yang dapat ditelusuri.

Keputusan: tetap memakai lookup sebagai fallback, tetapi jangan mengklaim
akurasi style. Untuk melatih classifier citra dibutuhkan dataset style
berlabel, misalnya FashionStyle14, dan anotasi jenis serta warna per item.

## 5. Cara mengulang

```text
python ml/scripts/16_eval_style.py
```
"""
    REPORT_PATH.write_text(report, encoding="utf-8")


def main():
    result = evaluate(load_lookup())
    write_outputs(result)
    print(f"Top-1: {result['top1']:.3f}")
    print(f"Top-3: {result['top3']:.3f}")
    print(f"Macro F1: {result['macro_f1']:.3f}")
    print(f"Baris dipakai: {result['used_rows']}/{result['sample_rows']}")
    print(f"Laporan: {REPORT_PATH.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
