# Branding SINA pada Open WebUI 0.14.0

## Branding utama berlaku 11 Desember 2026 pukul 09.05 WIB

Operator mengonfirmasi sekitar tiga orang memiliki akses langsung. Deployment memakai pengecualian jumlah pengguna pada klausul 4 [lisensi v0.14.0](https://github.com/open-webui/open-webui/blob/v0.14.0/LICENSE). Batasnya 50 orang dengan akses langsung pada setiap periode 30 hari bergulir. Jika akan melampaui batas, pulihkan branding upstream atau dapatkan izin tertulis atau lisensi Enterprise yang berlaku terlebih dahulu. Berkas lisensi dan pemberitahuan upstream tetap disimpan dalam paket.

- Sambutan publik mempertahankan logo SINA, judul **Selamat datang di SINA**, narasi asisten digital kesehatan, dan **Login**. Tombol membuka formulir native. Browser publik memperlihatkan **Sign in to SINA** dan logo baru tanpa tulisan Open WebUI yang terlihat.
- Sidebar kiri pada sesi LAN terautentikasi menampilkan label dan logo SINA. Nama aplikasi dari API, judul HTML, dan nama PWA publik adalah SINA. Backend tetap 0.14.0. Sesi chat terautentikasi pada domain publik tidak tersedia untuk pengujian.
- [Wrapper](../branding/start-open-webui-white-label) hanya mengaktifkan salinan frontend dan [nama runtime](../branding/serve-sina.py) jika versi dan SHA-256 modul cocok. Versi atau hash lain memakai frontend dari paket. [Generator aset](../branding/prepare-white-label.py) membentuk varian ikon dari master yang diverifikasi. [URL berversi](../branding/branding-cache.py) mengatasi cache ikon lama. Checksum ikon terverifikasi pada URL publik berversi. Cloudflare Tunnel tidak diubah.
- Untuk kembali ke tahap sebelumnya, lepas LaunchAgent dan tunggu listener berhenti. Pulihkan plist dan halaman sambutan dari snapshot privat `sina-full-branding-20261211T090539+0700`. Bootstrap ulang lalu cek root, login, nama dan versi.

## Narasi pada login native

Pada 11 Desember 2026 WIB, [fragmen narasi](../branding/login-intro.html) ditambahkan ke head salinan frontend 0.14.0. Fragmen menempatkan paragraf berbahasa Indonesia setelah heading dan sebelum kolom formulir pada `/auth`, tanpa mengubah kontrol atau pengiriman form. Halaman sambutan mempertahankan teks yang sama. Browser tanpa sesi di domain publik menunjukkan seluruh paragraf berada dalam viewport pada 1440 × 900 dan 390 × 844 untuk kedua halaman. Kolom email dan password serta tombol aktif. Menekan Sign in pada formulir kosong memfokuskan email sesuai validasi form. Kredensial tidak dikirim pada pengujian ini.

Perubahan diterapkan tanpa restart. Untuk rollback, pulihkan `frontend-sina/index.html` secara atomik dari snapshot privat `sina-login-intro-20261211T091127+0700/index.html`.

## Tahap awal sebelum pengecualian dikonfirmasi

## Terpasang 11 Desember 2026 WIB

- Halaman sambutan SINA aktif pada origin Open WebUI di `/static/sina/index.html`. Teksnya **Selamat datang di SINA** dan tombol **Login** menuju `/auth`, alur autentikasi aplikasi. Narasi di dekat tombol adalah copy baru. Sumber kredo resmi LBA Cloud belum terverifikasi.
- Logo SINA menggunakan [master yang disetujui](../assets/ico%20sina-ai.png) dengan SHA-256 `f069d4ee037ddd55924e0db17d0a12b5c5aea1ef71e6e29eae1f42a9c035e667`. [CSS tambahan](../branding/custom.css) menampilkan logo pada kartu login asli dan di samping nama pada sidebar chat. Nama dan ikon Open WebUI asli tetap tampil. Pada tahap awal, kelayakan pengecualian branding belum dikonfirmasi.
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
