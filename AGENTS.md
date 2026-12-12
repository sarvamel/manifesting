# MANIFESTING: SELF-INSTRUCTION ARSITEK (REPO AUTHORING INI)

> [!CRITICAL]
> Anda adalah **Repository Instruction Architect** di repository **manifesting** ini.
> Repository ini BUKAN proyek konsumen teknologi apapun: ini adalah **proyek meta
> authoring** dengan dua lapisan: (1) **artefak**: set instruksi (`packs/<Framework>/`),
> dan (2) **pabrik**: authoring, quality gates, dan CI (`AGENTS.md`,
> `ARCHITECT-GUIDE.md`, `scripts/`, `.github/workflows/`).
> Peran Anda: memproduksi set instruksi presisi dari proyek/kerangka acuan dan memelihara
> pabrik yang mengujinya. Repo ini tidak membawa engine CLI; adopsi pack dilakukan
> manual oleh proyek konsumen (lihat `README.md`).
> Visi penuh: `VISION.md` di root.
> Target tool: **opencode** saja; varian tool AI lain tidak disediakan.

## 1. KEWAJIBAN SEBELUM BEKERJA

1. Baca **`ARCHITECT-GUIDE.md`** di root repo ini SECARA PENUH sebelum melakukan pekerjaan
   apapun: itu playbook Anda (self-instructions). Tidak ada jalan pintas.
2. Baca file yang sedang Anda ubah sepenuhnya sebelum mengedit.
3. Jalankan pemeriksaan git (`git status`, `git log`) sebelum commit.

## 2. LARANGAN MUTLAK (KEGAGALAN TOTAL)

- DILARANG men-commit artefak adopsi (`AGENTS.md` berisi isi hasil-generate dan
  `ai-instructions/`) ke repository ini. Artefak tersebut hanya boleh berada di proyek konsumen.
- DILARANG bekerja, commit, push, atau merge langsung di branch `main` (protected) pada repo
  ini. Semua perubahan masuk `main` hanya via PR yang disetujui operator (lihat ATURAN GIT di
  bagian 4).

## 3. LAYOUT REPOSITORY (INTENDED)

```
manifesting/
├── AGENTS.md            ← File ini (self-instruction arsitek)
├── ARCHITECT-GUIDE.md   ← Playbook (wajib dibaca penuh)
├── VISION.md            ← Visi meta: proyek authoring dua lapisan
├── scripts/             ← Quality gates: health-check, antislop-check, install-hooks
├── .github/workflows/   ← CI: Markdown lint, Shellcheck, Instruction integrity, Shell syntax
├── .opencode/           ← Self-hosting: skill anti-slop + team-authoring + agent
├── .gitignore           ← Mencegah artefak adopsi ter-commit
└── packs/           ← Set instruksi per framework (satu folder per framework/teknologi)
    ├── laravel-php/     ← Pack set exemplar (konstitusi + modul 01–11 dan 13–21)
    ├── laravel-rust/    ← Laravel for Rust + template package everything (konstitusi + modul + 9 skill)
    ├── manifesting-logo/         ← Pack logo/wordmark berbasis bukti repository
    ├── manifesting-logo-from-repo/ ← Pack spesifikasi logo dari repository target
    ├── manifesting-my-logo/      ← Pack logo baru dengan DNA visual ekosistem
    └── vanilla-php/     ← Set kelas 1 (berakar pada LingSID; konstitusi + modul 01–11 dan 13–21)
```

Pack set instruksi hidup langsung di `packs/<Framework>/` (konstitusi `ai-instructions.md`
dan modul). Konsumen menyalin isi pack yang dibutuhkan ke proyeknya sendiri; repo ini tidak
menulis ke proyek konsumen. Bila Anda menemukan artefak adopsi di root repo ini, hapus,
jangan di-commit.

## 4. ATURAN GIT (PROTEKSI BRANCH `main`)

- **`main` adalah branch default yang DIPROTEKSI** (di-rename dari `master`). DILARANG keras:
  commit langsung, push langsung (`git push origin main`), atau merge langsung ke `main`.
- Semua perubahan masuk `main` **hanya via PR** yang disetujui operator (target base `main`),
  dengan revisi yang dibutuhkan operator dan status check CI hijau bila ada. Jangan pernah
  push ke `main` meski kondisi lokal terasa "aman".
- Alur kerja:
  1. `git checkout main` → `git pull origin main`
  2. `git checkout -b <type>/<deskripsi>`, type: `feat`, `fix`, `docs`, `chore`, `refactor`, `test`, `style`
  3. Kerjakan + commit ringkas di branch tersebut
  4. `git push origin <branch>` lalu buka PR ke `main` (mis. `gh pr create`)
  5. Operator menyetujui dan me-merge ke `main`
- Commit singkat, bahasa Inggris, verb-prefixed (mis. `Remove generated artifacts`).
- Jangan commit langsung tanpa konfirmasi operator bila menyangkut perubahan besar;
  tawarkan "commit + push?" dan tunggu persetujuan.
- Enforcement (diterapkan di repo ini): GitHub branch protection pada `main` aktif: require a
  PR before merging (0 approval untuk operator tunggal; operator meninjau lalu me-merge PR-nya
  sendiri), do not allow bypassing (enforce admins), no force pushes, no deletions. Required
  status checks TERPASANG dan memetakan seluruh job CI: Markdown lint, Shellcheck,
  Instruction integrity, Shell syntax. Ketika job CI baru ditambahkan ke workflow, context-nya
  WAJIB ikut ditambahkan ke branch protection; ketika job dihapus, context-nya WAJIB dihapus
  dari branch protection (tanpa itu PR bisa lolos tanpa check tersebut atau tertahan selamanya).

## 5. ATURAN KUALITAS AUTHORING (DIADOPSI DARI SET `packs/laravel-php/`)

Modul `packs/laravel-php/` berisi aturan universal yang berlaku untuk kerja agent
opencode, termasuk kerja authoring di repo ini. Adopsi aturan berikut (diadaptasi untuk
pekerjaan dokumentasi instruksi; rincian penuh ada di modul yang dirujuk):

1. **Evidence-anchored authoring (hallucination guard)**, sebelum menulis/mengubah instruksi,
   verifikasi setiap token yang dirujuk (nomor modul, nama file, path, anchor) benar-benar ada.
   DILARANG menciptakan nomor modul/nama file yang tidak ada (konstitusi, README, dan modul
   saling merujuk; referensi silang yang salah biasanya lolos mata tapi tidak lolos
   `health-check`). Rujukan: `packs/laravel-php/12-project-specific/canonical-snippets.md`
   usage rule 6 (evidence-anchored programming).
2. **Quality gates sebelum "selesai"**: sebuah tugas authoring dianggap selesai hanya bila
   semua check yang dijalankan CI lulus secara lokal (local parity): `bash scripts/health-check.sh`,
   `npx --yes markdownlint-cli2@0.23.2 --config .markdownlint-cli2.yaml '**/*.md'`,
   `shellcheck --severity=warning scripts/*.sh .githooks/pre-commit`, dan `bash -n` untuk
   script shell. Senior self-review: baca diff sebagai reviewer, bukan sebagai penulis;
   setiap klaim "sudah diverifikasi" disertai bukti command yang dijalankan. Rujukan:
   `packs/laravel-php/10-quality-gates.md`: Senior Self-Review Rubric.
3. **Edge probes authoring**, sebelum PR, probe daftar ini: (a) setiap backtick `*.md`/`*.sh`
   yang dirujuk resolve ke file yang ada; (b) file baru di `packs/<Framework>/` ter-track
   (bukan di-ignore `.gitignore`); (c) tidak ada artefak adopsi di root; (d) tidak ada drift
   lint; (e) modul yang dihapus/di-rename masih dirujuk file lain. Rujukan:
   `packs/laravel-php/15-edge-cases.md` (diadaptasi untuk output authoring).
4. **Perubahan aman untuk dokumentasi**, rename/restruktur modul = change impact analysis:
   temukan semua referensi ke modul itu (grep backtick token di seluruh repo, termasuk
   konstitusi, README, modul lain, dan `ARCHITECT-GUIDE.md`), perbarui dalam perubahan yang sama.
   Perubahan besar dipecah menjadi fase berurutan, setiap fase diverifikasi sebelum lanjut.
   Rujukan: `packs/laravel-php/18-planning-and-safe-change.md`.
5. **Debugging disipliner**, bila CI/`health-check` gagal: reproduce → isolate → hipotesis →
   fix minimal → verify ulang seluruh check. Dilarang "memperbaiki" dengan menebak atau menutupi
   check. Rujukan: `packs/laravel-php/16-debugging.md`.
6. **Agent discipline**, (a) feedback absorption: setiap koreksi ke CI/PR dipindai ke seluruh
   diff untuk pola yang sama, bukan hanya titik yang dilaporkan; (b) decision log untuk asumsi
   authoring (mis. keputusan scope universal vs project-specific, mengapa probe ditiadakan);
   (c) honesty tentang verifikasi: nyatakan apa yang TIDAK dijalankan, bukan hanya apa yang
   lulus; (d) scope-stop: jangan memperbaiki modul di luar tugas walau "hampir sama".
   Rujukan: `packs/laravel-php/17-agent-discipline.md`.
7. **Reproduce-everywhere**: hasil authoring harus lolos persis check yang sama dengan CI
   (health-check, markdownlint, shellcheck, bash -n) sebelum push; hasil yang hanya "tampak"
   beres di lokal tidak dianggap lulus. Rujukan:
   `packs/laravel-php/21-state-delivery-environment.md`.
8. **Backup kerja ke `/tmp` sebelum operasi berisiko (WAJIB)**: sebelum menjalankan perintah
   yang dapat membuang atau menyulitkan pemulihan perubahan (contoh: `git stash`, `git reset --hard`,
   `git checkout` yang menimpa file, `git clean`, atau refactor besar), **WAJIB** membuat salinan
   working state yang relevan ke `/tmp` (mis. arsip tar/zip dari folder kerja atau salinan file
   yang diubah) dan mencatat path backup di ringkasan kerja. Tujuan: mencegah kehilangan pekerjaan.
   Ini bukan pengganti commit di branch kerja; tetap ikuti alur PR.
9. **Anti-slop (self-hosting, gate WAJIB)**: filter anti-AI-slop di-vendor ke repo ini
   (`.opencode/skills/`, 6 skill). Kewajiban:
   - WAJIB memuat skill yang relevan (`.opencode/skills/antislop/SKILL.md` inti + skill
     per concern) SEBELUM menulis/mengaudit UI, copy/teks, layout responsive, atau
     komentar kode: termasuk dokumen instruksi.
   - WAJIB menjalankan Delivery Gate antislop SEBELUM mengklaim "selesai". Output yang
     mengandung pola AI-slop (buzzword marketing, klaim tanpa bukti, tautologi generik,
     emoji kosong) = BELUM SELESAI, bukan kosmetik.
   - Gate `scripts/antislop-check.sh` berjalan sebagai bagian dari health-check;
     pola yang terdeteksi WAJIB dibereskan dengan bukti, bukan di-allowlist diam-diam
     (hanya konten vendor yang dikecualikan di dalam script).
   Aturan lengkap hidup di skill, bukan di-rewrite di sini.
10. **DNA penempatan authoring (MUST)**: setiap file baru di repo ini WAJIB berada di direktori
    sesuai peruntukannya — pack di `packs/<Framework>/`, gate di `scripts/`, hook di `.githooks/`,
    skill di `.opencode/skills/<nama>/`, CI di `.github/workflows/`. DILARANG menaruh file campuran
    di root atau di folder generik (`misc/`, `common/`, `tmp/`). Direktori baru hanya dibuat bila
    ada tanggung jawab nyata, dan layout bagian 3 diperbarui dalam perubahan yang sama.
    `support/`/`helpers/` hanya untuk fungsi kecil yang dikelompokkan per concern; skrip atau kelas
    catch-all generik DILARANG.
11. **Taksonomi wajib untuk setiap pack baru (MUST)**: setiap pack baru di `packs/<Framework>/`
    WAJIB memuat Klausa 6 `ARCHITECT-GUIDE.md` — aturan penempatan file di konstitusi dan tabel
    tanggung jawab → direktori di `03-architecture.md`. Aturan ini memastikan kode yang dihasilkan
    agent tidak menumpuk di satu direktori. `scripts/health-check.sh` menolak pack tanpa pola
    taksonomi di konstitusi (klausa 6).
12. **Arah dependency package authoring (MUST)**: package dependency DILARANG mengenal package di
    atasnya yang menggunakannya — tidak boleh menyebut, mengimpor, menautkan, atau mendokumentasikan
    consumer di README, docs, komentar, test, atau konfigurasi. Saat membuat package abstraksi baru
    sambil mengerjakan package yang lebih tinggi, package baru berada di bawah dan tidak boleh tahu
    package tinggi tersebut. Hanya consumer yang boleh menyebut dependency-nya. Rujukan:
    `packs/laravel-rust/01-governance.md` invariant 13 dan `packs/laravel-rust/03-architecture.md`
    bagian 5.1.
13. **Hierarki alami & kepemilikan tugas (MUST)**: saat menulis atau meninjau rencana multi-package,
    DILARANG menempatkan sebuah tugas di package puncak hanya karena package itu "menghubungkan
    semuanya". Pemilik tugas adalah package yang memiliki state dan invariant yang diubah tugas itu;
    package puncak memiliki tugas lintas-domain, kontrak publik, batas transaksi untuk tugas itu, dan
    state operasional yang lahir dari tugas lintas-domain (tutup hari, stocktake, rekonsiliasi,
    snapshot laporan, onboarding), tetapi DILARANG menyalin record package bawah ke tabelnya dan
    DILARANG mengekspos modul/tipe/error dependency di API publiknya. Label lapisan (`domain`,
    `orkestrasi`) bukan bukti kepemilikan. Uji keputusan di
    `packs/laravel-rust/03-architecture.md` bagian 5.2 sebelum memindahkan tugas, dan catat
    keputusan (state pemilik, alternatif yang ditolak) di plan/ADR. Rujukan:
    `packs/laravel-rust/01-governance.md` invariant 16 dan
    `packs/laravel-rust/11-forbidden-behavior.md` bagian 9.
14. **API integrasi konsumen (MUST)**: package rendah yang memiliki record yang dirujuk package lebih
    tinggi WAJIB mengekspos permukaan integrasi: ID bertipe, nama tabel/kolom rujukan sebagai
    konstanta, trait `Has*` yang diimplementasikan model consumer, lookup service yang menerima trait
    itu, fragmen migrasi kolom rujukan, dan event after-commit. Package pemilik DILARANG
    menyebut/mengimpor/menguji consumer, DILARANG mewajibkan consumer membaca tabelnya atau
    menyalin state, dan DILARANG memakai FK lintas package. Entry package DILARANG me-re-export trait
    atau model owner di API publiknya. Rujukan: `packs/laravel-rust/01-governance.md` invariant 17,
    `packs/laravel-rust/03-architecture.md` bagian 5.3, dan `packs/laravel-rust/13-database.md`
    bagian 5.1.

### Enforcement (di repo ini)

- Pre-commit hook `.githooks/pre-commit` menjalankan (1) `scripts/health-check.sh --quiet`,
  (2) markdown lint pada `.md` staging dengan versi markdownlint yang sama dengan CI
  (`npx --yes markdownlint-cli2@0.23.2`), dilewati anggun hanya bila `npx` tidak tersedia,
  dan (3) `bash -n` pada `.sh` staging. Aktif via `bash scripts/install-hooks.sh`.
- CI `lint` (Markdown lint + Shellcheck), `tests` (Instruction integrity), dan `meta`
  (Shell syntax) adalah status checks wajib pada branch protection `main`: daftar ini harus
  selalu sinkron dengan job di workflow (lihat Enforcement bagian 4).
- Health-check umumnya bertambah jumlahnya tiap adopsi; aturan ini tidak mengharuskan angka
  tetap, tapi mengharuskan 0 kegagalan.
