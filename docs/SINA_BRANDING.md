# Branding SINA pada Open WebUI 0.14.0

## Terpasang 11 Desember 2026 WIB

- Halaman sambutan SINA aktif pada origin Open WebUI di `/static/sina/index.html`. Teksnya **Selamat datang di SINA** dan tombol **Login** menuju `/auth`, alur autentikasi aplikasi. Narasi di dekat tombol adalah copy baru. Sumber kredo resmi LBA Cloud belum terverifikasi.
- Logo SINA menggunakan [master yang disetujui](../assets/ico%20sina-ai.png) dengan SHA-256 `f069d4ee037ddd55924e0db17d0a12b5c5aea1ef71e6e29eae1f42a9c035e667`. [CSS tambahan](../branding/custom.css) menampilkan logo pada kartu login asli dan di samping nama pada sidebar chat. Nama dan ikon Open WebUI asli tetap tampil. Kelayakan pengecualian branding belum dikonfirmasi.
- `WEBUI_NAME=SINA` menghasilkan nama aplikasi **SINA (Open WebUI)**. URL root `/` membuka halaman sambutan bagi browser tanpa token sesi. Browser dengan sesi aktif tetap membuka chat. Rute `/auth`, tautan langsung, serta root dengan query atau fragmen tetap mengikuti alur asli. Konfigurasi Cloudflare Tunnel tidak diubah.

## Rute sambutan

[Aturan rute](../branding/welcome-route.js) dipasang sebagai skrip inline pertama di `<head>` pada salinan `index.html` frontend 0.14.0 yang dijaga versi. Aturan memakai keberadaan token browser sebagai petunjuk routing saja. Validasi sesi dan izin tetap ditangani Open WebUI. Skrip tidak membaca nilai token untuk keperluan lain. Browser dengan token lama diteruskan ke penanganan sesi asli. Jika penyimpanan browser tidak bisa dibaca, gunakan alur asli.

Browser LAN tanpa sesi membuka sambutan dari root, lalu Login membuka formulir asli tanpa putaran. Browser LAN dengan sesi aktif langsung membuka chat di root dan logo SINA ada di sidebar. Pemeriksaan HTTPS pada domain publik mengembalikan HTTP 200 untuk halaman root, script routing yang tertanam, halaman sambutan, CSS tambahan dan logo dengan checksum master. Perilaku browser diverifikasi pada origin LAN; sesi autentikasi domain publik belum diuji. Snapshot privat `sina-welcome-20261211T083937+0700/index.html` dapat dipulihkan ke `frontend/index.html` menggunakan penggantian file atomik. Perubahan ini diterapkan tanpa restart.

## Pemeliharaan dan pemulihan

`STATIC_DIR` menunjuk direktori di luar paket Python. Tempatkan halaman dari [sumber HTML](../branding/index.html) di subdirektori `sina` dan salin ikon ke `sina/logo.png`. Pada salinan tersebut, ubah URL relatif ikon menjadi `./logo.png`. Paket menyalin aset bawaannya ke direktori static saat startup, sementara subdirektori `sina` bertahan. CSS diterapkan dari salinan frontend eksternal di `~/sina-ai/branding/0.14.0/frontend`. [Wrapper launchd](../branding/start-open-webui) meneruskan argumen start asli dan mengaktifkan salinan frontend hanya untuk 0.14.0. Pada versi berbeda, frontend bawaan dipakai. Regenerasikan overlay dari distribusi baru dan uji tampilannya sebelum mengganti versi yang diizinkan wrapper.

Snapshot privat `sina-landing-20261211T082953+0700/original.plist` memulihkan konfigurasi sebelum halaman dan CSS. Lepas job, tunggu listener berhenti, pulihkan plist, lalu bootstrap ulang dan cek versi serta login. Percobaan bootstrap awal sempat bertumpang tindih dengan job yang masih berhenti. Layanan dimuat ulang dan deploy berhasil setelah verifikasi penghentian.

## Verifikasi

Browser LAN menampilkan halaman sambutan dan memuat logo. Dari sesi terpisah tanpa cookie login, tombol Login membuka formulir asli, dengan logo tambahan terverifikasi di kartu login. Dari sesi terautentikasi, sidebar memperlihatkan nama dan ikon bawaan beserta logo SINA. Origin melaporkan 0.14.0 dan PNG favicon bawaan memiliki checksum yang sama sebelum dan sesudah deploy. Pengujian sintetis wrapper memverifikasi pemilihan overlay pada 0.14.0 dan fallback versi lain.

Bukti sitasi RAG pada tingkat dokumen serta uji restore backup di staging masih terbuka. [Laporan Fase 0](https://github.com/viacom-id/sina-webui/pull/8#issuecomment-7606290930)

## Ketentuan upstream

Klausul 4 pada paket terpasang dan [lisensi v0.14.0](https://github.com/open-webui/open-webui/blob/v0.14.0/LICENSE) mewajibkan merek asli dipertahankan kecuali jumlah pengguna individu dengan akses langsung tidak melebihi 50 pada setiap jendela bergulir 30 hari, ada izin tertulis khusus dari pemegang hak, atau ada lisensi Enterprise yang secara eksplisit mencakup perubahan. Jika dasar izin dikonfirmasi, perubahan berikutnya tetap perlu pemeriksaan pada login, sidebar, judul, PWA, dan permukaan lain yang relevan.
