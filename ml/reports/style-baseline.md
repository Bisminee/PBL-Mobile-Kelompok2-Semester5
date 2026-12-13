# Baseline Style (M6.5b)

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
  `ml/reports/style_usage_sample.csv` berisi 943 baris apparel.
- Sampel tidak acak: 300 baris pertama untuk Casual, Sports, dan Formal, serta
  seluruh baris Smart Casual dan Party yang tersedia.
- Label: kolom `usage` sebagai proksi style, bukan label style visual.
- Pemetaan: `casual`, `sporty`, `commuter`, `preppy`, `elegant`.
- Baris yang dipakai: 891. Dilewati: 28 anak, 24 articleType.
- Metode: lookup `ml_style` top-1 dan top-3, gender dan usia mengikuti aplikasi
  (`adult`). Anak dilewati karena aplikasi selalu memakai `adult`.

## 2. Hasil

| Metrik | Nilai |
|---|---:|
| Top-1 accuracy | 0.187 |
| Top-3 hit rate | 0.618 |
| Macro F1 | 0.154 |

Macro F1 dihitung hanya dari style yang memiliki support aktual.

| Style | Support | Precision | Recall | F1 |
|---|---:|---:|---:|---:|
| casual | 273 | 0.221 | 0.187 | 0.202 |
| commuter | 290 | 0.467 | 0.221 | 0.300 |
| elegant | 22 | 0.000 | 0.000 | 0.000 |
| preppy | 21 | 0.000 | 0.000 | 0.000 |
| sporty | 285 | 0.510 | 0.182 | 0.269 |

## 3. Confusion matrix top-1

Matriks ini menampilkan semua label yang muncul sebagai prediksi, termasuk
style yang tidak memiliki support aktual.

| aktual \ prediksi | casual | commuter | elegant | minimalist | preppy | sporty | streetwear | vintage |
|---|---|---|---|---|---|---|---|---|
| casual | 51 | 27 | 7 | 83 | 9 | 13 | 48 | 35 |
| commuter | 143 | 64 | 1 | 1 | 6 | 36 | 0 | 39 |
| elegant | 2 | 17 | 0 | 1 | 2 | 0 | 0 | 0 |
| preppy | 9 | 8 | 0 | 0 | 0 | 1 | 0 | 3 |
| sporty | 26 | 21 | 2 | 71 | 1 | 52 | 90 | 22 |

## 4. Kesimpulan

Lookup `ml_style` belum terbukti akurat untuk label gaya. Top-1 hanya
0.187 dan macro F1 0.154. Top-3
0.618 menunjukkan sebagian sinyal masih tertangkap, tetapi belum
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
