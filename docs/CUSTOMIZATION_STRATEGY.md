# Strategi kustomisasi SINA AI

Penilaian berikut menggunakan kode upstream yang diperiksa dan batas lisensi di [kajian lisensi](LICENSE_REVIEW.md). Hasilnya bersifat sementara sampai versi dan konfigurasi Mac mini diketahui.

| Pendekatan | Kompatibilitas upgrade | Pemeliharaan | Fleksibilitas UI | Keamanan | Performa | Lisensi | Deploy dan rollback |
| --- | --- | --- | --- | --- | --- | --- | --- |
| A. Konfigurasi resmi | Tinggi bila opsi tetap didukung | Rendah | Terbatas pada opsi rilis | Alur auth dan peran native | Hampir setara baseline | Tetap periksa efek opsi pada atribusi | Simpan nilai lama dan uji cara pemulihan sesuai rilis |
| B. Lapisan branding eksternal | Tinggi untuk halaman publik terpisah | Rendah hingga sedang | Tinggi di halaman sendiri, terbatas di aplikasi | Jaga isolasi origin dan alur auth native | Tambahan navigasi awal | Pertahankan identitas aplikasi upstream | Versi dan rollback halaman terpisah |
| C. Frontend upstream versi terkontrol | Sedang hingga rendah karena konflik merge | Tinggi | Tinggi | Perlu regresi auth, roles, API, CSP dan XSS setiap upgrade | Mirip native jika bundle setara | Periksa hak modifikasi, distribusi dan notices | Build reproducible dengan pin commit dan artifact sebelumnya |
| D. Patch frontend sesuai versi | Rendah, sensitif terhadap layout dan hash | Tinggi | Sedang hingga tinggi | Patch mismatch dapat merusak auth atau asset integrity | Dekat native setelah patch, cache perlu divalidasi | Syarat yang sama dengan modifikasi upstream | Gate berdasarkan versi dan hash, tolak mismatch, pulihkan artifact awal |
| E. Frontend independen dengan API resmi | Bergantung kontrak API | Tinggi | Tertinggi | Perlu pembuktian sesi, peran, RBAC dan pembatasan akses | Potensi hop tambahan, ukur streaming | Periksa terms API dan lisensi aset yang dipakai | Deploy terpisah dan rollback route/frontend setelah validasi |

## Rekomendasi sementara

Uji **A dengan atribusi upstream dipertahankan** pada staging terlebih dahulu. Di snapshot upstream yang diperiksa, `WEBUI_NAME` menambahkan “(Open WebUI)” ketika nama diubah. Kode `CUSTOM_NAME` ditandai sebagai legacy dan dapat memanggil layanan eksternal saat startup, sehingga jangan mengandalkannya sebelum dukungan, mekanisme dan izin untuk rilis aktual dikonfirmasi. [env.py](https://github.com/open-webui/open-webui/blob/f8e9e6cef585b4bb83029d717ac4bef47ddb2a28/backend/open_webui/env.py#L993) · [config.py](https://github.com/open-webui/open-webui/blob/f8e9e6cef585b4bb83029d717ac4bef47ddb2a28/backend/open_webui/config.py#L188)

Jika A memiliki batas visual yang menghalangi kebutuhan, pertimbangkan **B** berupa halaman SINA milik sendiri yang menautkan ke Open WebUI. Hindari injeksi HTML/JS, reverse proxy yang menulis ulang konten, iframe untuk auth, dan penyamaran atribusi. Evaluasi **E** jika kebutuhan inti tetap belum terpenuhi. Sebelum memilih E, buktikan bahwa API versi target menyediakan paritas untuk sesi, peran, model, streaming, history, lampiran, KB/RAG dan admin. Referensi endpoint chat di commit upstream hanya membuktikan keberadaannya di commit tersebut. [Endpoint chat](https://github.com/open-webui/open-webui/blob/f8e9e6cef585b4bb83029d717ac4bef47ddb2a28/backend/open_webui/main.py#L1075)

C dan D memerlukan izin yang sesuai dan alasan teknis terdokumentasi. Pilihan final membutuhkan bukti versi yang aktif, daftar opsi resmi, kelayakan branding dan hasil staging.

## Rencana staging untuk Open WebUI 0.14.0

Paket 0.14.0 yang aktif membaca `WEBUI_NAME` dari environment proses. Jika nama berubah dari default, paket menambahkan ` (Open WebUI)`. Distribusi Python yang terpasang menyertakan `LICENSE`, `LICENSE_NOTICE`, dan `LICENSE_HISTORY`. Penilaian hak branding mengacu pada artefak tersebut dan keputusan operator.

1. Buat staging 0.14.0 pada port dan direktori data terpisah dengan akun serta dokumen sintetis. Catat baseline login, chat Ollama, dan hasil RAG dengan bukti sitasi per dokumen.
2. Uji `WEBUI_NAME=SINA AI` sebagai pengaturan launchd di staging. Verifikasi tampilan `SINA AI (Open WebUI)` dan atribusi pada desktop serta ponsel. Simpan perubahan konfigurasi di luar paket Python.
3. Gunakan master ikon SINA yang disetujui, tagline *Intelligent Healthcare Assistant*, dan token [design system](DESIGN_SYSTEM.md) pada halaman SINA terpisah jika opsi resmi tidak bisa menampilkan elemen tersebut sambil mempertahankan atribusi. Halaman tersebut cukup menaut ke login Open WebUI.
4. Ulangi tes login, chat, dan RAG di staging. Simulasikan upgrade terpin, pulihkan konfigurasi awal, dan jalankan lagi tes. Catat hasilnya pada branch dan PR Fase 1 sebelum mengajukan deployment.
