# Changelog

Semua perubahan menonjol pada proyek ini dicatat di file ini.

Format mengikuti [Keep a Changelog](https://keepachangelog.com/id/1.1.0/), dan versi
mengikuti [Semantic Versioning](https://semver.org/). Versi diambil dari git tag
(tidak ada file manifest yang memuat field `version`; versi ditentukan oleh tag).

## [Unreleased]

### Removed

- WebUI (`ainstruct webui`): direktori `web/`, `src/Web/`, `WebuiCommand`,
  `TemplateFileService`, test web, dan job CI `WebUI smoke test`.
- `operator-memory/` beserta bootstrap, backup, restore, metrics, skill, dan job CI
  terkait (`Template integrity`, `Bootstrap local-only`, `Backup/restore cycle`,
  `Metrics local-only`).
- Engine CLI `ainstruct` (`bin/`, `src/`, `tests/`, `composer.json`/`composer.lock`,
  konfigurasi PHP tooling, dan `vendor/`) beserta seluruh subcommand distribusi,
  template manager, init, status, reset, wipe, dan author. Repo kini hanya berisi
  template, dokumen, dan quality gates; adopsi template dilakukan manual. Job CI
  `PHP lint`, `Distribution smoke test`, dan `PHPUnit` ikut dihapus. Detektor
  `ainstruct-detect.txt` pada setiap template juga dihapus.

### Changed

- Pack `laravel-rust`: rilis ke registry (crates.io atau registry lain) wajib konfirmasi manual
  operator untuk crate dan versi yang tepat sebelum `cargo publish`, tag pemicu publish, atau
  `PUBLISH_CRATE=true`; dry run bukan otorisasi. Aturan ditambahkan di konstitusi,
  `01-governance.md`, `02-agent-workflow.md`, `08-git.md`, `09-tools.md`, `10-quality-gates.md`,
  `11-forbidden-behavior.md`, `21-state-delivery-environment.md`, modul template, dan skill
  `creating-laravel-rust-packages`.
- `README.md`, `AGENTS.md`, `ARCHITECT-GUIDE.md`, dan `VISION.md` ditulis ulang ke
  model dua lapisan tanpa engine CLI: adopsi manual oleh proyek konsumen, quality gates
  tinggal health-check, markdownlint, shellcheck, dan `bash -n`.
- Audit anti-slop pada dokumen authoring aktif (root, `.opencode/`, dan template):
  em dash pada prosa, heading, dan komentar penanda diganti koma, titik dua, titik,
  atau tanda kurung; beberapa kalimat yang menjadi comma splice diperbaiki. Isi
  kode snippet verbatim tidak diubah kecuali komentar penanda `// BAD`.
  Pembuka `17-agent-discipline.md` dirapikan dari negative parallelism dan
  buzzword.
- Repo ditargetkan khusus opencode: dokumen authoring dan template menyebut opencode,
  bukan AI coding agent generik. Dukungan varian tool lain dihapus dari README,
  `AGENTS.md`, `ARCHITECT-GUIDE.md`, `VISION.md`, `.gitignore`, health-check, dan
  template. Adopsi tetap manual: `ai-instructions.md` disalin sebagai `AGENTS.md`
  beserta folder `ai-instructions/`.
- Repo diganti nama menjadi `manifesting` (dari `AI-Instructions`): judul, badge,
  path adopsi, logo, self-instruction agent, dan referensi template diselaraskan.
  `README.md` ditata ulang menjadi bagian isi repository, cara kerja, adopsi,
  komponen sistem, pembuatan set instruksi, klausa wajib, aturan repo, dan status.
- Rename agen default menjadi `manifesting`: `default_agent` di
  `.opencode/opencode.json`, heading di `.opencode/agents/manifesting.md`, dan
  komentar di `.gitignore` diselaraskan ke nama baru.

## [0.4.0] - 2026-09-22

### Added

- `ainstruct webui` sesi OpenCode: jalankan `opencode run` dari browser, pantau
  output live (polling output real-time; sebelum SSE: polling 2 detik),
  hentikan proses, lanjutkan sesi via session ID manual, dan hapus catatan
  sesi. Proses di-spawn terdetach (`escapeshellarg`, tanpa shell bebas).
  WebUI tetap bind `127.0.0.1` (tidak berubah); template built-in
  terproteksi; webui tidak menjalankan distribusi. Enam endpoint API v1
  terdokumentasi di README WebUI (dihapus pada [Unreleased]).
- Streaming output via **SSE** (Server-Sent Events): endpoint
  `GET /api/opencode/sessions/{id}/stream` menyajikan `text/event-stream`
  (SSE chunk + done event + headers). Frontend memakai `EventSource` sehingga
  output tampil real-time tanpa delay polling; daftar sesi tetap di-polling
  3 detik.
- Environment variable: `AINSTRUCT_OPENCODE_BIN` untuk menentukan path binari
  opencode, `AINSTRUCT_STATE_HOME` / `XDG_STATE_HOME` untuk state directory
  sesi webui.

### Tests

- `tests/Feature/Web/OpencodeApiTest.php`: 14 test, 62 assertion — status,
  start, stop, delete, list (dengan validasi input), destruktif force, dan
  origin guard. Fixture `tests/Fixtures/bin/fake-opencode` (spawn tanpa model
  asli).

### Catatan

- Rilis ini mencakup PR #60 (sesi opencode di WebUI) dan PR #61 (streaming
  output via SSE). Branch protection `main` kini mewajibkan 13 status checks
  (termasuk GitGuardian Security Checks).
- Terverifikasi: health-check 128 pass, phpunit 121/121 (475 assertion),
  pint/phpstan lokal hijau, CI Lint / Meta / Tests / WebUI smoke test sukses
  di `main`.

## [0.3.0] - 2026-09-21

### Added

- `ainstruct webui`: server lokal + antarmuka browser untuk mengelola template
  (list/create/clone/update/delete/path + penjelajah dan editor file). Reuse
  Actions yang sama dengan CLI sehingga proteksi built-in, validasi, dan sumber
  kebenaran identik. PHP bawaan `php -S` tanpa dependency runtime tambahan;
  default bind `127.0.0.1` dengan guard origin lokal; built-in hanya bisa dibaca;
  operasi destruktif butuh konfirmasi `force: true`; path traversal dan symlink
  keluar ditolak. Ringkasan API di README WebUI (dihapus pada [Unreleased]).
- `template create --from <sumber>` dan `template update --from <sumber>` untuk
  mengimpor template dari sumber git (URL `https`/`ssh` atau jalur repo lokal).
  Sumber dicatat ke `ainstruct.source` di dalam template; `template update` tanpa
  `--from` menarik ulang dari sumber tersimpan. Opsi `--ref <branch|tag>` untuk
  mem-pin ref tertentu. Impor memakai `git clone` dan hasilnya salinan tanpa `.git/`.

### Fixed

- `template create --from ~/repo` dan sumber git bertanda tilde kini berhasil
  diimpor: tilde diekspansi ke direktori home sebelum `git clone` (sebelumnya
  `escapeshellarg` memblokir ekspansi, sumber `~/...` tak pernah bisa dipakai).
- `template clone` tidak lagi mewarisi `ainstruct.source` dari template sumber.
  Klon adalah salinan independen; `template update` pada klon tidak akan menarik
  ulang dari repo asal sumber.

### CI

- Workflow Tests kini menjalankan phpunit dan smoke test WebUI (`php -S` + API +
  tipe MIME aset statis) sehingga regresi router ikut terdeteksi di CI.

### Catatan

- Rilis ini mencakup PR #57 (WebUI + impor git) dan PR #58 (perbaikan tilde,
  clone, penguatan CI). Branch protection `main` kini mewajibkan 12 status
  checks (termasuk PHPUnit dan WebUI smoke test).
- Terverifikasi: health-check 128 pass, pint/phpstan/phpunit lokal hijau,
  CI Lint / Meta / Tests sukses di `main`.

## [0.2.5] - 2026-09-20

Rilis pertama yang di-tag (tag git `v0.2.5`).

### Added

- Pack set **`packs/vanilla-php/`** (PR #53): konstitusi `ai-instructions.md` +
  modul 01–11 dan 13–21 + `12-project-specific/` (`pack-baseline.md` & `canonical-snippets.md`) +
  README + detektor `ainstruct-detect.txt` — untuk proyek PHP vanilla dengan DI Laravel
  (Illuminate Container), pola Action + RuledActionContract.

### Catatan

- Riwayat sebelum rilis ini tidak di-tag; isi v0.2.4 (tanpa tag) mencakup cleanup dead
  code (PR #52) dan migrasi agent ke layout agents/ V2 (PR #51).
- Terverifikasi: health-check 127 pass, CI Lint / Meta / Tests sukses di `main`.

[0.2.5]: https://github.com/wahfix/manifesting/releases/tag/v0.2.5
[0.3.0]: https://github.com/wahfix/manifesting/releases/tag/v0.3.0
[0.4.0]: https://github.com/wahfix/manifesting/releases/tag/v0.4.0
