# Branding SYIFFA pada Open WebUI 0.14.0

## Diterapkan 11 Desember 2026 (WIB)

LaunchAgent menetapkan `EnvironmentVariables.WEBUI_NAME=SYIFFA`. Runtime sendiri menambahkan atribusi `(Open WebUI)`. Instalasi Python 0.14.0 dan penyimpanan produksi tetap dipakai. `/api/version`, nama dari `/api/config`, dan judul tab browser terverifikasi setelah restart. Sesi yang sudah login memuat kembali composer di browser. Percobaan bootstrap pertama mengembalikan kode 5. Konfigurasi lama dipulihkan dan job dimuat kembali. Percobaan kedua memberi waktu untuk pelepasan job sebelum bootstrap dan berhasil.

## Logo dan tampilan

Instalasi ini menyalin logo bawaan dari aset frontend saat startup. Jalur `CUSTOM_NAME` bersifat legacy dan mengambil aset melalui layanan eksternal. Opsi lokal yang terverifikasi adalah nama aplikasi melalui `WEBUI_NAME`. Kandidat visual yang ditemukan adalah wordmark produk **Babul Syiffa Glossy Gold Logo**, PNG 2172 × 724. Dokumen desain repositori menyebut ikon **SINA AI**. Konfirmasi master khusus **SYIFFA** dan permukaan yang disetujui sebelum memasang logo. Jalur terisolasi untuk wordmark dan gaya adalah halaman SYIFFA terpisah yang menaut ke login Open WebUI. Penggantian logo bawaan memerlukan dasar izin dan pendekatan yang terbukti bertahan saat upgrade.

## Pemulihan dan audit

Salinan plist awal disimpan dengan izin 0600 di `~/sina-ai/backups/branding-20261211T082348+0700/original.plist`. Untuk rollback, bootout job di domain GUI akun layanan, tunggu job dan listener berhenti, pulihkan plist awal, jalankan bootstrap, lalu cek `/api/version` dan nama bawaan di `/api/config`. Uji lagi alur pengguna setelah setiap perubahan.

Uji Fase 0 mendapati login, chat, dan jawaban dengan koleksi Knowledge terlampir. Sitasi pada tingkat dokumen dan uji restore staging masih terbuka. [Bukti di PR #8](https://github.com/viacom-id/sina-webui/pull/8#issuecomment-7606290930)
