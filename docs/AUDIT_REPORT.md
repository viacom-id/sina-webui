# Laporan audit Fase 0 — Open WebUI

Issue [#1](https://github.com/viacom-id/sina-webui/issues/1). Aktivasi produksi 0.14.0 dan backup terverifikasi. Login dan chat lulus. Kueri koleksi menghasilkan jawaban, dengan verifikasi sitasi per dokumen dan restore staging masih terbuka.

## Pemeliharaan 11 Desember 2026 (WIB)

- SSH dari MacBook ke Mac mini berhasil. Instalasi yang sudah tersedia menggunakan Open WebUI 0.14.0 di venv Python 3.11. Proses lama dilaporkan menjalankan 0.13.3.
- LaunchAgent `com.sina.webui` dihentikan dengan `launchctl bootout` pada domain GUI operator. Job dipastikan tidak terdaftar dan `lsof` tidak menemukan listener TCP 3000 sebelum proses salin.
- Backup lokal dibuat di `~/sina-ai/backups/<timestamp>` dengan `umask 077`. Salinan diverifikasi dengan perbandingan direktori dan byte plist sebelum restart. Total 3,0 GiB teralokasi, terdiri dari instalasi 2,7 GiB, data 295 MiB, dan satu blok plist 4 KiB. Direktori utama berizin 0700, plist 0600, dan pemeriksaan tidak menemukan ACL tambahan atau izin grup/publik pada entri selain symlink. Uji restore staging masih terbuka.
- Job dimuat kembali dengan `launchctl bootstrap`, berstatus running, dan origin loopback TCP 3000 mengembalikan `{"version":"0.14.0"}` pada `/api/version` (field versi). Konfigurasi Cloudflare Tunnel tidak diubah.
- Login dari LAN berhasil. Chat sementara menerima jawaban. Ollama lokal melaporkan 0.40.14, menghasilkan teks melalui API lokal, dan memperlihatkan model chat yang sama termuat ketika pengujian Open WebUI berlangsung.
- Kueri melalui chat sementara dengan koleksi Knowledge terlampir selesai dan menyebut koleksi yang dipakai dalam teks jawaban. UI tidak menampilkan sitasi per dokumen. Uji alur koleksi berhasil, dan bukti retrieval pada tingkat dokumen masih terbuka.

## Bukti yang sudah diperiksa

- Basis audit: `main` pada `4446f057fced5f5aa94a5798a1f7779a7778b619`. AGENTS.md, README, seluruh dokumen yang ada dan Issue #1–#6 ditinjau. Repositori berisi dokumen dan aset, tanpa sumber instalasi produksi.
- Master ikon di `assets/ico sina-ai.png` berukuran 1309 × 1201, PNG RGBA transparan. SHA-256 `f069d4ee037ddd55924e0db17d0a12b5c5aea1ef71e6e29eae1f42a9c035e667` sama dengan `assets/sina-icon.png` di [PR aset #7](https://github.com/viacom-id/sina-webui/pull/7). `assets/Logo SINA AI.png` adalah logo dengan wordmark. [Lihat ikon asli](../assets/ico%20sina-ai.png)
- Workspace berjalan di Linux x86_64. Portal SSH yang terlihat mengarah ke workspace Cloud. Tidak ditemukan alias SSH terkait SINA atau jalur ke Mac mini yang dapat digunakan. Pemeriksaan HTTPS URL publik menghasilkan penolakan CONNECT 403 dari proxy Cloud sebelum respons origin. Ini belum memberi informasi tentang status aplikasi atau tunnel produksi.
- Commit referensi upstream `f8e9e6cef585b4bb83029d717ac4bef47ddb2a28` menunjukkan frontend SvelteKit/Vite dan backend FastAPI yang menyajikan direktori static dan build frontend. Lokasi bundle berbeda antara checkout sumber dan paket Python. Ini referensi upstream dan perlu dicocokkan dengan rilis yang berjalan. [Frontend](https://github.com/open-webui/open-webui/blob/f8e9e6cef585b4bb83029d717ac4bef47ddb2a28/package.json) · [Backend](https://github.com/open-webui/open-webui/blob/f8e9e6cef585b4bb83029d717ac4bef47ddb2a28/backend/open_webui/main.py)

## Pemeriksaan lanjutan dari Cloud

- `main` pada `e85ec6f4f694296783d56f432976f98e37fb46ed` sudah memuat PR #8. Skrip audit pada branch Fase 0 cocok dengan salinan di merge tersebut, lulus `bash -n`, dan sudah ditinjau untuk akses file, perintah yang dipanggil, serta keluaran. Inspeksi ini berlaku untuk salinan Git, karena file pada Mac belum dapat dibaca.
- Uji SSH noninteraktif ke port 22 pada alamat LAN yang diberikan operator menghasilkan `Connection refused` setelah mengisolasi konfigurasi klien SSH Cloud yang bermasalah. Sesi tidak mencapai pertukaran host key atau autentikasi. Snapshot jaringan Cloud menunjukkan VPN belum dikonfigurasi. Penolakan koneksi dari Cloud belum menjelaskan kondisi port 22 dari jaringan operator.
- Permintaan HTTPS ke `/api/version` mendapat penolakan CONNECT 403 dari proxy Cloud sebelum menerima respons origin. Versi aktif, metode pemasangan, branding, penyimpanan, Ollama, RAG dan konfigurasi layanan masih menunggu bukti operator. Fase 0 belum siap disetujui.

### Memverifikasi dan menjalankan skrip yang sudah ada

Pada Terminal Mac mini, atau setelah masuk melalui SSH dari perangkat yang berada di LAN yang sama, jalankan perintah berikut. Jika SSH meminta autentikasi, masukkan kredensial hanya di prompt Terminal. Pada koneksi pertama, cocokkan fingerprint SSH dengan fingerprint yang diperoleh dari Mac mini melalui jalur tepercaya.

```bash
(
  set -e
  cd "$HOME/sina-ai/audit"
  printf '%s  %s\n' \
    '5d9f5ef3310b28534cbc31777fd45f5ea271c899c32e6ffb686fbd0002e7649b' audit.sh |
    /usr/bin/shasum -a 256 -c -
  BASH_ENV= /bin/bash -n ./audit.sh
  BASH_ENV= /bin/bash ./audit.sh
)
```

Checksum mengacu pada [skrip yang sudah ditinjau di merge PR #8](https://github.com/viacom-id/sina-webui/blob/e85ec6f4f694296783d56f432976f98e37fb46ed/scripts/audit.sh). Ketidakcocokan checksum atau kegagalan pemeriksaan sintaks menghentikan rangkaian sebelum eksekusi. Jika gagal, laporkan hasil pemeriksaannya untuk ditinjau. Operator dapat memakai daftar bukti di bawah untuk melengkapi inventaris. Rekomendasi sementara tetap konfigurasi resmi dengan atribusi dipertahankan, menunggu versi dan opsi yang terverifikasi.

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
