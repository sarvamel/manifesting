# Pack: manifesting-logo

Set instruksi ini membantu agent **menjelajahi sebuah repository (repo target)**, mengekstrak
**nama, filosofi, tujuan, dan fungsi** proyek, lalu menghasilkan **rekomendasi brand/logotype**
berupa teks/markdown: arah gaya, tipografi/font (dengan alasan), palet arah, dan panduan
penerapan ringkas. Output utama adalah **rekomendasi**, bukan file gambar final.

## Apa yang dihasilkan

- Ringkasan positioning repo (nama, tagline/tesis jika ada, tujuan, fungsi, audiens implisit).
- Rekomendasi **logotype/wordmark direction** (bentuk, bobot, spasi huruf, mood) yang konsisten
  dengan jejak visual repo bila ada (mis. `assets/logo.svg`).
- Rekomendasi **font/typography** (1–3 pilihan utama + fallback + alasan berbasis evidence dari
  repo: README, VISION, docs, gaya copy, stack frontend).
- Catatan implementasi: contoh pemakaian (heading/body), jarak aman, dan hal yang dihindari.

## Aturan preview via HTTP (wajib saat ada artefak preview)

Jika pekerjaan menghasilkan **artefak preview logo** (mis. `preview/logo-preview.html`,
`preview/logo.svg`, atau halaman HTML sederhana), agent **wajib**:

1. Menyimpan artefak preview di dalam repo kerja yang sedang dibahas (lokasi yang jelas,
   mis. `preview/` atau folder yang disepakati) dan menyebut path-nya.
2. Memberikan **instruksi preview via HTTP lokal** yang bisa dijalankan langsung, contoh:

   ```bash
   cd <folder-yang-berisi-preview> && python3 -m http.server 4173
   ```

   lalu buka `http://127.0.0.1:4173/<file-preview>.html` (atau path yang sesuai).

3. Menyatakan bahwa preview **bukan artefak final** kecuali pengguna mengonfirmasi.

Jika tidak ada artefak preview yang dihasilkan, bagian ini tidak berlaku.

## Cara pakai (ringkas)

1. Salin isi pack ini ke proyek konsumen sesuai pola manifesting (lihat `README.md` root repo
   manifesting).
2. Arahkan agent ke **repo target** yang akan dianalisis (path lokal atau konteks repo aktif).
3. Agent mengikuti `ai-instructions.md` dan modul terkait, lalu mengeluarkan dokumen
   rekomendasi (markdown).

## Batasan

- Tidak menggantikan desainer; rekomendasi bersifat panduan berbasis bukti dari repo.
- Jangan mengarang fakta (nama proyek, lisensi, tujuan) di luar yang tertulis di repo target.
- Jika informasi tidak ditemukan, nyatakan “tidak ditemukan di repo” daripada menebak.
