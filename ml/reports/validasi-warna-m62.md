# Laporan Validasi Pencocokan Warna (M6.2)

- **PIC:** Izza Dhafira Fanani
- **Dataset Uji:** 45 foto pakaian nyata (`ml/reports/val_warna_nyata.csv`)
- **Acuan Pemetaan:** 16 keluarga warna internal (`ColorFamily`) -> 14 warna tabel ML (`ml_pair_score`)

## Hasil Evaluasi

| Tahap | Metode | Akurasi 16 Warna Aplikasi | Akurasi 14 Warna Tabel ML | Target |
|---|---|---:|---:|---|
| Baseline | K-Means (k=3) + CIELAB default | 42.2% (19/45) | 48.9% (22/45) | >= 70% |
| Kalibrasi LCh | Crop dada + filter latar/kulit + CIELAB LCh berbobot | **71.1% (32/45)** | **73.3% (33/45)** | **Lulus** |

## Ringkasan Perbaikan
1. **Pemilahan Zona Netral & Kromatik LCh:** Memisahkan piksel akromatik ($C^* < 7.2$) berdasarkan lightness ($L^*$) untuk membedakan `white`, `gray`, dan `black` tanpa tercampur warna pastel.
2. **Kalibrasi Titik Acuan Kain:** Menyesuaikan titik referensi CIELAB untuk warna kain seperti `navy`, `olive`, `maroon`, dan `purple` serta memberi bobot lebih pada sumbu kromatik ($a^*, b^*$).
3. **Pemfokusan Area Pakaian:** Memfokuskan area potong pada bagian dada/tengah serta menyaring piksel latar studio putih dan kulit (`YCrCb`).

## Lampiran Artefak
- Notebook evaluasi: `ml/notebooks/remapping_warna_sera_z.ipynb`
- Label ground truth: `ml/reports/val_warna_nyata.csv`
- Detail prediksi per foto: `ml/reports/hasil_evaluasi_warna_m62.csv`
- Confusion matrix 14 warna ML: `ml/reports/confusion_matrix_warna_m62.png`
