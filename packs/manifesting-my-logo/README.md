# Pack: manifesting-my-logo

Pack ini memandu agent menghasilkan **logo baru yang konsisten secara style dengan ekosistem**
(`manifesting`, `depot-laravel-rust`, `everything-laravel-rust`). Fokusnya: kesamaan DNA visual
dan aturan produksi yang dapat diulang.

## DNA ekosistem (ringkas)

- Kanvas rujukan: **520×200** (`viewBox="0 0 520 200"`).
- Satu titik di atas nama: rujukan `cx="260.00" cy="47.75" r="4.5"`.
- Warna rujukan: dot `#7FA6C9` atau `#7B93E8` (pilih satu, nyatakan), teks/mark utama `#1F2A44`.
- Gaya: minimal, teknis, wordmark-led; hindari gradien/bayangan berat kecuali diminta eksplisit.

Lihat `assets-anak-anak/` dan `12-project-specific/pack-baseline.md`.

## Aturan preview via HTTP (wajib jika ada artefak preview)

Jika membuat preview HTML/SVG yang dibuka via server lokal:

1. Sebut path file.
2. Perintah: `cd <folder-preview> && python3 -m http.server 4173`
3. URL: `http://127.0.0.1:4173/<file>.html`
4. Nyatakan “preview untuk review, bukan final kecuali dikonfirmasi”.
