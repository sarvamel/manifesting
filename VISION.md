# manifesting: Proyek Meta Authoring

> Repositori ini bukan sekadar kumpulan pack instruksi.
> Ini adalah **proyek meta**: sistem yang **memproduksi** dan **menguji** set
> instruksi opencode untuk proyek konsumen.
>
> Set instruksi di repo ini ditargetkan hanya untuk **opencode**.

## Dua Lapisan

```
LAPISAN 1: ARTEFAK (yang dikonsumsi proyek konsumen)
├── packs/laravel-php/      set instruksi berakar pada LingSID (konstitusi + modul 01–11 dan 13–21)
├── packs/vanilla-php/  set kelas 1 berakar pada LingSID (konstitusi + modul 01–11 dan 13–21)
└── packs/laravel-rust/ set laravel-rust 0.1.6 + Inertia/React/TypeScript (konstitusi + modul 01–11 dan 13–21)

LAPISAN 2: PABRIK (yang memproduksi & menjaga lapisan 1)
├── AGENTS.md        self-instruction arsitek (peran, larangan, aturan git)
├── ARCHITECT-GUIDE.md   playbook authoring (wajib dibaca penuh)
├── scripts/         health-check, antislop-check, install-hooks
└── .github/workflows/  CI: markdownlint, shellcheck, integrity, shell syntax
```

- **Lapisan 1 + 2** membentuk bengkel authoring: instruksi dibuat, diuji, lalu
  disalin ke proyek konsumen.
- **Kapabilitas sistem, bukan pack**: tim authoring multi-agent dan filter anti-AI-slop
  hidup di lapisan 2 (protokol internal + gate), tidak terdistribusi sebagai set instruksi.
- **Konsumen tetap memiliki kendali**: setiap proyek konsumen menyalin pack yang
  dibutuhkannya lalu menyesuaikannya sendiri.

## Prinsip Self-Hosting

Aturan yang repo ini tulis untuk agent opencode **berlaku untuk kerja repo ini
sendiri**: evidence-anchored authoring, quality gates sebelum "selesai", edge
probes, change impact analysis, debugging disipliner, agent discipline, dan
reproduce-everywhere (diadopsi dari `packs/laravel-php/` ke `AGENTS.md` §5).

Artinya: **mesin ini memproduksi instruksi menggunakan standar yang sama dengan
instruksi yang diproduksinya.** Tidak ada dua standar, untuk konsumen dan untuk
diri sendiri.

## Siklus Hidup Sebuah Instruksi

```
DIPRODUKSI → DIUJI → DIADOPSI → DISESUAIKAN
   authoring    health-check     salin manual      per proyek
                + CI              ke proyek         (di proyek)
```

1. **Diproduksi**: set instruksi dibuat/diperbarui di `packs/<Framework>/` (L1) memakai
   playbook `ARCHITECT-GUIDE.md` (L2).
2. **Diuji**: setiap perubahan harus lolos `scripts/health-check.sh`, markdownlint,
   shellcheck, dan bash -n (L2; CI di `.github/workflows/`).
3. **Diadopsi**: proyek konsumen menyalin isi `packs/<Framework>/` ke strukturnya
   sendiri (`ai-instructions.md` → `AGENTS.md` dan seterusnya); repo ini tidak menulis
   ke proyek konsumen.
4. **Disesuaikan**: setiap proyek hidup di lingkungannya sendiri dan menyesuaikan
   salinannya; data proyek tidak kembali ke repo ini.

## Konsekuensi Praktis

- **Arah pengembangan utama repo ini = meta**: memperbaiki pabrik (L2) sama
  pentingnya dengan memperbaiki set instruksi (L1).
- **Setiap proyek konsumen adalah entitas yang berbeda**: pack yang sama
  disalin, lalu proyek menyesuaikannya sendiri.
- **Batasan tetap berlaku**: repo ini BUKAN proyek konsumen; artefak adopsi
  tidak pernah di-commit ke sini; `main` dilindungi (lewat PR). Repo ini tidak
  membawa engine CLI: adopsi pack dilakukan manual oleh konsumen.
- **Kejujuran skala**: lapisan meta adalah investasi. Nilainya terukur dari
  seberapa presisi instruksi yang diproduksi dan seberapa mulus proyek konsumen
  mengadaptasinya.

## Keputusan Operasional (Anchor)

Keputusan operator (2026-12-06, dicatat pada percakapan authoring ini):

- Repository ini **tetap** dipertahankan sebagai **pabrik authoring instruksi**
  (dua lapisan: L1 artefak, L2 pabrik), bukan diubah menjadi proyek konsumen.
- Pabrik ini **dirawat dan dikembangkan dengan menggunakan dirinya sendiri**
  (self-hosting: aturan L2 berlaku pada kerja authoring repo ini) dan dengan
  **skill hasil produksinya**.
- Repo ini **memproduksi skill/instruksi untuk agent AI** (target: opencode) yang
  kemudian disalin/dipakai oleh proyek konsumen; kualitas output dibuktikan oleh
  quality gates repo ini (`scripts/health-check.sh`, markdownlint, shellcheck, `bash -n`),
  bukan oleh klaim.

Keputusan ini mempertegas, bukan mengganti, prinsip yang sudah ada di dokumen ini
dan di `AGENTS.md`.
