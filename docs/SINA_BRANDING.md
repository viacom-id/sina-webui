# Branding SINA pada Open WebUI 0.14.0

LaunchAgent produksi memakai `EnvironmentVariables.WEBUI_NAME=SINA`. Open WebUI sendiri menambahkan atribusi `(Open WebUI)`. Setelah restart, `/api/config` dan judul tab menampilkan **SINA (Open WebUI)**, `/api/version` tetap 0.14.0, dan sesi yang sudah masuk memuat composer. Nama sementara dikoreksi sebelum pembaruan ini. Tunnel dan aset aplikasi bawaan tidak diubah.

## Halaman masuk SINA

[Preview HTML](../branding/index.html) memakai master [ikon SINA](../assets/ico%20sina-ai.png), palet hijau dan aksen emas dari [design system](DESIGN_SYSTEM.md), serta tampilan responsif terang/gelap. Halaman ditayangkan terpisah dari paket Python. Saat staging, konfigurasikan tautan **Masuk ke SINA** ke origin login yang disetujui. Tautan relatif `/auth` pada sumber sesuai untuk hosting dengan route login pada origin yang sama. Tidak ada formulir kredensial pada halaman SINA. Preview belum terpasang pada routing produksi.

Rilis yang terpasang menyalin logo bawaan dari aset frontend saat startup. Nama aplikasi memiliki konfigurasi lokal yang terverifikasi. Penggantian logo di UI native masih memerlukan opsi yang didukung dan peninjauan izin penggunaan merek. Untuk perubahan tampilan yang bisa dipelihara lintas versi, uji halaman SINA terpisah dengan atribusi Open WebUI dan autentikasi asli.

## Rollback dan status audit

Untuk kembali ke konfigurasi pra-branding, pulihkan plist dari snapshot `branding-20261211T082348+0700/original.plist` di folder backup privat. Snapshot berikutnya menyimpan nama sementara dan hanya digunakan untuk memulihkan langkah koreksi itu. Lepas job, tunggu pelepasan listener, pulihkan plist, bootstrap ulang, dan periksa nama serta versi pada origin.

Fase 0 membuktikan login, chat, serta respons dengan koleksi terlampir. Bukti sitasi per dokumen dan restore staging masih terbuka. [Ringkasan audit](https://github.com/viacom-id/sina-webui/pull/8#issuecomment-7606290930)
