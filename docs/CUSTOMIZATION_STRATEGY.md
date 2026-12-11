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
