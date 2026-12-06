# manifesting

<p align="center">
  <img src="assets/logo.svg" alt="manifesting: Instruction Architecture" width="340">
</p>

<p align="center">
  <a href="https://github.com/wahfix/manifesting/actions"><img src="https://github.com/wahfix/manifesting/workflows/tests/badge.svg" alt="Tests"></a>
  <a href="https://github.com/wahfix/manifesting/actions"><img src="https://github.com/wahfix/manifesting/workflows/lint/badge.svg" alt="Lint"></a>
</p>

**Proyek meta authoring untuk set instruksi opencode.**

Repository ini adalah bengkel authoring, bukan proyek konsumen. Di sini set instruksi
opencode diproduksi dan diuji, lalu disalin secara manual ke proyek konsumen (mis. LingSID).
Target tool hanya **opencode**; varian tool AI lain tidak disediakan.

Baca **`VISION.md`** untuk gambaran dua lapisan (artefak dan pabrik) beserta siklus hidup
instruksi.

## Isi Repository

```
manifesting/
├── AGENTS.md            ← Self-instruction arsitek (peran, larangan, aturan git)
├── ARCHITECT-GUIDE.md   ← Playbook authoring (wajib dibaca penuh sebelum bekerja)
├── README.md            ← Orientasi repo, adopsi, dan status pack
├── VISION.md            ← Visi meta: proyek authoring dua lapisan
├── CHANGELOG.md         ← Riwayat perubahan
├── LICENSE              ← Lisensi MIT
├── assets/logo.svg      ← Logo repository
├── scripts/             ← Quality gates: health-check, antislop-check, install-hooks
├── .githooks/pre-commit ← Hook pre-commit (health-check, markdownlint, bash -n)
├── .github/workflows/   ← CI: Markdown lint, Shellcheck, Instruction integrity, Shell syntax
├── .markdownlint-cli2.yaml ← Konfigurasi markdownlint
├── .gitignore           ← Mencegah artefak adopsi ter-commit
├── .opencode/           ← Self-hosting: skill anti-slop, skill team-authoring, subagent
└── packs/           ← Set instruksi per framework
    ├── laravel/         ← Set exemplar, berakar pada LingSID
    │   ├── ai-instructions.md            ← Konstitusi (entry point)
    │   ├── modul 01–11, 13–21      ← Modul universal (01–11 + 13–21)
    │   ├── 12-project-specific/      ← Invarian per proyek dan bank snippet
    │   │   ├── lingusid.md
    │   │   └── canonical-snippets.md
    │   └── README.md
    └── vanilla-php/     ← Set kelas 1 (berakar pada LingSID)
        ├── ai-instructions.md            ← Konstitusi (entry point)
        ├── modul 01–11, 13–21      ← Modul universal (01–11 + 13–21)
        ├── 12-project-specific/      ← Keputusan kanonik pack dan bank snippet
        │   ├── pack-baseline.md
        │   └── canonical-snippets.md
        └── README.md
```

`packs/<Framework>/` adalah sumber authoring. Proyek konsumen menyalin bagian yang
dibutuhkannya; repo ini tidak menulis ke proyek konsumen. Jangan menaruh artefak adopsi
(`AGENTS.md` hasil salinan dan folder `ai-instructions/`) di root repo ini.

## Cara Kerja

1. **Produksi.** Set instruksi ditulis di `packs/<Framework>/`.
   - `packs/laravel/` berakar pada proyek **LingSID** (Laravel 12 + Inertia/Vue 3 +
     TypeScript). Aturan arsitektur, coding standards, naming, testing, security, git, tools,
     dan quality gates diambil dari kode nyata proyek.
   - `packs/vanilla-php/` adalah set kelas 1 berakar pada LingSID: konstitusi, modul 01–11 dan 13–21, keputusan
     kanonik pack, dan bank snippet.
   - Set berakar pada kode nyata (`packs/laravel/`) menyimpan potongan kode
     verbatim dengan anchor `path:line`; set `packs/vanilla-php/` menyimpan
     bentuk kanonik ter-deklarasikan (bukan verbatim), dengan anchor `pack canonical:`.
     Kedua bentuk menjadi acuan format yang harus ditiru identik oleh agent berikutnya,
     termasuk penanda pola rusak (`// BAD`) yang dilarang ditiru.
2. **Adopsi (proyek konsumen, opencode).** Agent/pengguna proyek konsumen mengambil pack
   langsung dari repo ini (git), lalu menyalin hanya bagian yang dibutuhkan. Tidak ada CLI.

   ```bash
   # di root proyek konsumen: ambil repo manifesting sebagai sumber pack (sekali)
   git clone --depth 1 https://github.com/sarvamel/manifesting.git /tmp/manifesting

   # pilih pack yang diperlukan, lalu salin ke proyek konsumen
   mkdir -p ai-instructions
   cp /tmp/manifesting/packs/laravel/ai-instructions.md AGENTS.md
   cp /tmp/manifesting/packs/laravel/README.md /tmp/manifesting/packs/laravel/0*.md /tmp/manifesting/packs/laravel/1*.md /tmp/manifesting/packs/laravel/2*.md ai-instructions/
   cp -r /tmp/manifesting/packs/laravel/12-project-specific ai-instructions/
   rm -rf /tmp/manifesting
   ```

   opencode membaca `AGENTS.md` sebagai instruksi utama dan folder `ai-instructions/`
   sebagai modul rujukan. Tidak ada file hasil salinan yang boleh di-commit ke repo
   authoring ini.

   **Update pack terpasang:** pull sumber terbaru, lalu salin ulang pack yang sama (perintah yang sama).

   **Hapus pack spesifik:** hapus file hasil salinan pack tersebut dari proyek konsumen
   (mis. `AGENTS.md` dan `ai-instructions/` untuk pack yang dipasang). Sumber di repo ini
   tidak berubah.

3. **Self-hosting.** Aturan kualitas di `packs/laravel/` juga berlaku
   untuk repo ini: evidence-anchored authoring, quality gates, edge probes, change impact
   analysis, debugging disipliner, agent discipline, dan reproduce-everywhere. Aturan ini
   diadopsi ke `AGENTS.md` bagian 5 dan ditegakkan oleh pre-commit hook serta CI.

## Komponen Sistem (Bukan Pack)

Repo ini memakai dua komponen internal yang tidak termasuk pack di `packs/`:

- **Tim authoring**: skill `team-authoring` dan subagent di `.opencode/agents/` untuk
  review arsitektur, evidence check, quality gates, dan konsistensi scope.
- **Filter anti-AI-slop**: skill self-hosting `.opencode/skills/antislop*` dan gate
  `scripts/antislop-check.sh` (bagian dari health-check). Upstream MIT
  [miqdadbadjuber/anti-slop](https://github.com/miqdadbadjuber/anti-slop), di-vendor pada
  commit `396f232` (termerge di `0f08e63`).

Konsumen yang membutuhkan filter anti-slop menyalin `.opencode/skills/antislop*` ke
proyeknya. Panduan pemakaian ada di modul `10-quality-gates.md` pada set yang diadopsi.

## Membuat Set Instruksi Baru

Ikuti `ARCHITECT-GUIDE.md` secara penuh. Ringkasnya:

1. Baca playbook `ARCHITECT-GUIDE.md`.
2. Eksplorasi repository target (tujuh fase, termasuk koleksi snippet kanonik).
3. Analisis coding style, peletakan file, model fitur, testing, dan error handling.
4. Pelajari `packs/laravel/` sebagai **reference bar**: target kualitas minimum
   (bagian 6D playbook).
5. Buat folder `packs/<Framework>/` dengan konstitusi, modul 01–11 dan 13–21, dan `12-project-specific/`.
6. Tulis dengan evidence anchor dan snippet kanonik verbatim.
7. Verifikasi diri (bagian 9 playbook).
8. Jalankan quality gates: `bash scripts/health-check.sh`, markdownlint, shellcheck, `bash -n`.
9. Laporkan ringkasan ke operator.

## Klausa Wajib Set Hasil Generasi

Setiap set wajib memuat KLAUSA 1–5 (detail penuh di `ARCHITECT-GUIDE.md` bagian 6):

1. **Khusus proyek target**, tanpa hubungan atau referensi ke repository contoh mana pun.
2. **Dilarang bekerja langsung di branch `main`**: wajib branch baru.
3. **Commit message ringkas** mengikuti format standar proyek.
4. **Inisiasi git wajib** bila proyek baru belum berupa repository git.
5. **Protokol `MASTER_BUILD_SPECIFICATION.md`**: wajib dibaca sebelum kode apa pun. Bila
   file tidak ada, agent wajib berhenti, bertanya ke operator secara mendetil, lalu membuat
   spec lengkap dan presisi sebelum menulis kode (LEVEL 2; pelanggaran = KEGAGALAN TOTAL).

## Aturan Repo

Aturan lengkap ada di `AGENTS.md` bagian 4. Ringkasnya: `main` dilindungi dan hanya
menerima perubahan via PR; kerja di branch pendek dari `main`; commit ringkas berbahasa
Inggris; artefak adopsi tidak boleh berada di root repo ini.

## Status

| Set | Status | Catatan |
|-----|--------|---------|
| `packs/laravel/` | Aktif | Berakar pada LingSID; konstitusi + modul 01–11 dan 13–21 + invariant proyek di `12-project-specific/lingusid.md` + bank snippet kanonik; memuat protokol MASTER_BUILD_SPECIFICATION. Self-instruction arsitek (`AGENTS.md` bagian 5) mengadopsi aturan kualitas universal dari set ini. |
| `packs/vanilla-php/` | Aktif | Berakar pada LingSID (kelas 1): konstitusi + modul 01–11 dan 13–21 + keputusan kanonik di `12-project-specific/pack-baseline.md` + bank snippet kanonik; masuk pada rilis v0.2.5. |
