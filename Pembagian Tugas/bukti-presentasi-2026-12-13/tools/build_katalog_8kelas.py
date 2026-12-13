"""Membuat test set katalog 8 kelas untuk evaluasi TFLite Sera-Z.

Sumber: Fashion Product Images (styles.csv + images/) yang sudah ada di
ml/data/raw/fashion-products. Mapping, balancing, dan split mengikuti notebook
test_dataset_Yolov11n.ipynb: maksimal 3.000 gambar per kelas, seed 42, split
70/15/15 stratified. Hanya split test yang diekspor.

Cara pakai:
    python build_katalog_8kelas.py --raw <fashion-products> --out <folder_test>
"""
from __future__ import annotations

import argparse
import json
import os
import shutil
from pathlib import Path

import pandas as pd
from sklearn.model_selection import train_test_split

SEED = 42
MAX_PER_CLASS = 3000
IMG_EXT = {".jpg", ".jpeg", ".png"}

RELABEL_ARTICLE = {
    "Tshirts": "topwear", "Shirts": "topwear", "Tops": "topwear",
    "Kurtas": "topwear", "Kurtis": "topwear", "Tunics": "topwear",
    "Sweatshirts": "topwear", "Sweaters": "topwear", "Lounge Tshirts": "topwear",
    "Jackets": "outerwear", "Blazers": "outerwear", "Rain Jacket": "outerwear",
    "Nehru Jackets": "outerwear", "Waistcoat": "outerwear", "Shrug": "outerwear",
    "Jeans": "bottomwear", "Shorts": "bottomwear", "Trousers": "bottomwear",
    "Track Pants": "bottomwear", "Tracksuits": "bottomwear", "Leggings": "bottomwear",
    "Jeggings": "bottomwear", "Tights": "bottomwear", "Capris": "bottomwear",
    "Skirts": "bottomwear", "Patiala": "bottomwear", "Churidar": "bottomwear",
    "Salwar": "bottomwear", "Salwar and Dupatta": "bottomwear",
    "Rain Trousers": "bottomwear", "Lounge Pants": "bottomwear",
    "Lounge Shorts": "bottomwear",
    "Dresses": "one piece", "Jumpsuit": "one piece", "Rompers": "one piece",
}


def assign_label(row) -> str | None:
    article = row["articleType"]
    master = row["masterCategory"]
    sub = row["subCategory"]
    if article in RELABEL_ARTICLE:
        return RELABEL_ARTICLE[article]
    if master == "Footwear":
        return "footwear"
    if master == "Accessories":
        return "bag" if sub == "Bags" else "accessories"
    if master == "Apparel":
        return None  # pakaian yang tidak terpetakan dibuang
    return "other"


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--raw", type=Path, required=True,
                    help="Folder fashion-products berisi styles.csv dan images/")
    ap.add_argument("--out", type=Path, required=True,
                    help="Folder test yang akan dibuat")
    ap.add_argument("--force", action="store_true", help="Timpa folder test lama")
    args = ap.parse_args()

    if args.out.exists():
        if not args.force:
            raise SystemExit(f"{args.out} sudah ada. Pakai --force untuk menimpa.")
        shutil.rmtree(args.out)
    args.out.mkdir(parents=True)

    df = pd.read_csv(args.raw / "styles.csv", on_bad_lines="skip")
    df["image_path"] = df["id"].apply(
        lambda x: str(args.raw / "images" / f"{x}.jpg")
    )
    df = df.dropna(subset=["id", "masterCategory", "subCategory", "articleType"])
    df = df[df["image_path"].apply(os.path.isfile)]
    df = df.drop_duplicates(subset=["id"]).copy()
    df["label"] = df.apply(assign_label, axis=1)
    data = df.dropna(subset=["label"]).copy()

    # Sama dengan notebook: sample per kelas, urutan kelompok terurut.
    parts = [
        g.sample(n=min(len(g), MAX_PER_CLASS), random_state=SEED)
        for _, g in data.groupby("label", sort=True)
    ]
    balanced = pd.concat(parts, ignore_index=True)
    train, temp = train_test_split(
        balanced, test_size=0.30, random_state=SEED,
        stratify=balanced["label"],
    )
    val, test = train_test_split(
        temp, test_size=0.50, random_state=SEED,
        stratify=temp["label"],
    )

    manifest = []
    for row in test.itertuples(index=False):
        dst_dir = args.out / row.label
        dst_dir.mkdir(parents=True, exist_ok=True)
        dst = dst_dir / f"{row.id}.jpg"
        shutil.copy2(row.image_path, dst)
        manifest.append({
            "id": str(row.id),
            "label": row.label,
            "source": row.image_path,
            "test_file": str(dst.relative_to(args.out)),
        })

    pd.DataFrame(manifest).to_csv(args.out / "manifest.csv", index=False)
    info = {
        "source": str(args.raw),
        "seed": SEED,
        "max_per_class": MAX_PER_CLASS,
        "valid_images": len(df),
        "mapped_images": len(data),
        "balanced_images": len(balanced),
        "train": len(train),
        "val": len(val),
        "test": len(test),
        "test_per_class": test["label"].value_counts().sort_index().to_dict(),
    }
    (args.out / "split-info.json").write_text(
        json.dumps(info, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
    )

    print(f"Test set: {args.out}")
    print(f"Jumlah test: {len(test)}")
    print(test["label"].value_counts().sort_index().to_string())
    print("Manifest:", args.out / "manifest.csv")


if __name__ == "__main__":
    main()
