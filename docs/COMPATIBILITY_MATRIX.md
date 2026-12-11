# Matriks kompatibilitas

| Lingkungan atau versi | Bukti | Branding dan frontend | Status upgrade |
| --- | --- | --- | --- |
| Produksi Mac mini | Versi, metode pemasangan dan service menunggu bukti | Belum dinilai | Target dan jalur migrasi belum disetujui |
| Upstream `v0.6.5` | [LICENSE tag](https://github.com/open-webui/open-webui/blob/v0.6.5/LICENSE) | Referensi historis BSD 3-Clause. Periksa lisensi artefak, aset dan kewajiban notices | Tidak diuji |
| Upstream `v0.6.6` | [LICENSE tag](https://github.com/open-webui/open-webui/blob/v0.6.6/LICENSE) | Referensi historis dengan klausul khusus branding dan pengecualian di lisensi tersebut | Tidak diuji |
| Upstream `f8e9e6cef585b4bb83029d717ac4bef47ddb2a28` | [Kode](https://github.com/open-webui/open-webui/tree/f8e9e6cef585b4bb83029d717ac4bef47ddb2a28) | SvelteKit/Vite, FastAPI, konfigurasi nama dengan atribusi pada kode yang ditinjau | Referensi kode, tanpa eksekusi atau simulasi migrasi |

Sebelum menandai pasangan versi sebagai kompatibel, catat versi sumber dan target, commit atau digest artefak, metode install, Python atau container dan arsitektur, basis data serta vector store, versi Ollama, dan perubahan lisensi. Jalankan staging dengan data sintetis. Buktikan autentikasi, signup/approval, roles, pemilihan model, streaming, history, lampiran, KB/RAG, Cloudflare-equivalent routing, persistensi, Safari iOS, Android, desktop, mode terang/gelap, aksesibilitas, serta backup dan restore. Simpan hasil uji per pasangan versi dan artefak. Ulangi penilaian ketika versi, lisensi, atau metode instalasi berubah.
