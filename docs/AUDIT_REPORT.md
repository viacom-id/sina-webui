# Laporan audit Fase 0 — Open WebUI

Issue [#1](https://github.com/viacom-id/sina-webui/issues/1). Status: inventaris repositori dan referensi upstream selesai, verifikasi produksi menunggu operator. Fase 0 tetap terbuka sampai bukti dievaluasi dan operator menyetujui audit.

## Bukti yang sudah diperiksa

- Basis audit: `main` pada `4446f057fced5f5aa94a5798a1f7779a7778b619`. AGENTS.md, README, seluruh dokumen yang ada dan Issue #1–#6 ditinjau. Repositori berisi dokumen dan aset, tanpa sumber instalasi produksi.
- Master ikon di `assets/ico sina-ai.png` berukuran 1309 × 1201, PNG RGBA transparan. SHA-256 `f069d4ee037ddd55924e0db17d0a12b5c5aea1ef71e6e29eae1f42a9c035e667` sama dengan `assets/sina-icon.png` di [PR aset #7](https://github.com/viacom-id/sina-webui/pull/7). `assets/Logo SINA AI.png` adalah logo dengan wordmark. [Lihat ikon asli](../assets/ico%20sina-ai.png)
- Workspace berjalan di Linux x86_64. Portal SSH yang terlihat mengarah ke workspace Cloud. Tidak ditemukan alias SSH terkait SINA atau jalur ke Mac mini yang dapat digunakan. Pemeriksaan HTTPS URL publik menghasilkan penolakan CONNECT 403 dari proxy Cloud sebelum respons origin. Ini belum memberi informasi tentang status aplikasi atau tunnel produksi.
- Commit referensi upstream `f8e9e6cef585b4bb83029d717ac4bef47ddb2a28` menunjukkan frontend SvelteKit/Vite dan backend FastAPI yang menyajikan direktori static dan build frontend. Lokasi bundle berbeda antara checkout sumber dan paket Python. Ini referensi upstream dan perlu dicocokkan dengan rilis yang berjalan. [Frontend](https://github.com/open-webui/open-webui/blob/f8e9e6cef585b4bb83029d717ac4bef47ddb2a28/package.json) · [Backend](https://github.com/open-webui/open-webui/blob/f8e9e6cef585b4bb83029d717ac4bef47ddb2a28/backend/open_webui/main.py)

## Bukti yang perlu dikonfirmasi

| Area | Informasi awal atau batas deteksi | Bukti minimum dari operator |
| --- | --- | --- |
| Host dan direktori | Mac mini M4 dengan macOS, `~/sina-ai/` dan `~/sina-ai/webui-data/` disebut di dokumentasi | Versi macOS, chip, keberadaan direktori dan peran lokasi aktual, dengan jalur disanitasi |
| Versi, instalasi dan Python | Skrip membaca metadata paket pada lokasi kandidat | Versi dari UI atau metadata runtime aktif, cara pemasangan, versi Python dan venv, atau tag dan digest image Open WebUI |
| Proses dan layanan | Skrip menghitung kecocokan nama proses, job dan plist | Mekanisme startup, domain launchd, ringkasan RunAtLoad/KeepAlive dan konfirmasi apakah job berjalan |
| Frontend dan aset | Skrip menandai lokasi bundle, source dan static yang umum | Cara build atau paket aktif, sumber aset yang dilayani, titik override yang didukung rilis |
| Branding | Nama dan aset aktif belum diketahui | Opsi admin yang tersedia, nama/logo dan atribusi yang terlihat, serta status override yang pernah dipasang |
| Basis data dan storage | Marker SQLite/WAL, uploads dan vector storage hanya menandakan keberadaan | Jenis DB dan vector store, peran lokasi penyimpanan, persistensi volume, cakupan backup dan bukti restore staging bila tersedia |
| KB dan RAG | Direktori kandidat tidak membuktikan KB atau RAG aktif | Status fitur, tipe vector store, provider embedding/retrieval dan cara akses dijaga |
| Ollama | Proses dan direktori kandidat tidak membuktikan koneksi aplikasi | Versi Ollama, mode lokal/remote, konfirmasi integrasi dari panel admin |
| Cloudflare | Proses dan YAML kandidat tidak membuktikan route aktif | Mode tunnel, status layanan dan topologi menuju origin, termasuk apakah origin hanya dapat diakses sesuai arsitektur yang disetujui |
| Lisensi dan upgrade | Lisensi berbeda antar rilis. Belum ada target upgrade | Tag/commit atau image digest, dasar izin branding, target upgrade, catatan migrasi dan bukti staging |

## Menjalankan inventaris di Mac mini

1. Salin [audit.sh](../scripts/audit.sh) dari branch audit ke Mac mini melalui jalur yang sudah disetujui. Jalankan dari sesi lokal akun operator Open WebUI, tanpa sudo. Gunakan direktori kerja terpisah dari instalasi.
2. Jalankan `/bin/bash audit.sh`. Jika direktori berbeda, gunakan `/bin/bash audit.sh "/jalur/aplikasi" "/jalur/data"`. Keluaran menuju stdout. Skrip hanya memeriksa metadata, marker file serta nama proses dan job. Skrip tidak menjalankan aplikasi, membuka DB, mengirim permintaan jaringan, membaca konfigurasi tunnel, atau menyalin data.
3. Cocokkan kandidat dengan UI admin dan konfigurasi layanan yang ditinjau secara lokal. Untuk Docker, operator dapat mengidentifikasi image dengan `docker ps --format '{{.Image}}'` dan memeriksa digest image yang relevan secara lokal. Untuk launchd, tinjau plist yang dikenal secara lokal dan bagikan status startup saja. Periksa branding, RAG, Ollama, serta tunnel melalui panel yang sudah tersedia. Hindari mengirim keluaran mentah konfigurasi, log, nama model privat, tangkapan layar halaman dengan data nyata, atau identifier akun.
4. Tinjau keluaran sebelum membagikannya ke Issue #1. Bagikan versi, tipe provider, topologi umum dan peran jalur yang disanitasi. Gunakan “belum terverifikasi” untuk pemeriksaan yang tidak bisa dipastikan.

## Validasi dan pembatalan

Skrip diperiksa dengan `bash -n` dan skenario sintetis Linux dengan perintah macOS pengganti. Jalur Linux asli, kasus versi ditemukan atau hilang, marker data, dan pembatasan keluaran diuji. Eksekusi macOS asli menunggu operator. Tidak ada migrasi atau konfigurasi untuk dibatalkan. Jika PR perlu ditarik setelah merge, revert commit audit pada repositori.
