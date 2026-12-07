# OPENCODE INSTRUCTION SYSTEM: CONSTITUTION (Sumber Kebenaran Tunggal)

File ini adalah **konstitusi** dari sistem instruksi untuk opencode di proyek ini. Konstitusi ini memastikan arsitektur, workflow, dan standar engineering tetap konsisten.

> [!CRITICAL]
> **PROTOKOL WAJIB: BACA SEBELUM MENULIS KODE**
>
> Anda DILARANG melakukan perubahan kode, migrasi, handler, action, service, atau UI SEBELUM membaca:
>
> 1. **File ini**, konstitusi: prioritas, scope, workflow, quality gates.
> 2. **`01-governance.md`**: hierarchy, conflict resolution, rule scope.
> 3. **`02-agent-workflow.md`**: workflow wajib.
> 4. **Modul proyek yang berlaku di `12-project-specific/`**.
> 5. **`MASTER_BUILD_SPECIFICATION.md` di root proyek**: spesifikasi build proyek yang detil, presisi, dan lengkap (nama, fitur, database design, konvensi, dependensi, alur bisnis). Jika file ini **tidak ada**, Anda WAJIB BERHENTI, bertanya secara mendetil kepada operator/programmer yang menugaskan, lalu **membuat file ini secara lengkap dan presisi** sebelum menulis kode apapun (lihat bagian 12).
>
> PELANGGARAN = KEGAGALAN TOTAL. TIDAK ADA PENGECUALIAN.

---

## 1. CARA MEMBACA SISTEM INSTRUKSI

Setiap agent WAJIB membaca file dalam urutan berikut:

1. **Konstitusi ini**: memahami hierarki, prioritas, scope, workflow, dan gates.
2. **`01-governance.md`**: aturan meta dan resolusi konflik.
3. **`02-agent-workflow.md`**: urutan kerja wajib.
4. **Modul topikal yang relevan** (`03`–`11`, `13`–`21`) sesuai teknologi dan tugas.
5. **Modul project-specific** (`12-project-specific/`) yang cocok dengan repository saat ini.
6. **`MASTER_BUILD_SPECIFICATION.md`** di root proyek: spesifikasi build proyek (bagian 12). Jika tidak ada, buat terlebih dahulu via diskusi mendetil dengan operator.

Jangan hanya membaca README. Jangan menyimpulkan dari nama file. Baca seluruh modul yang relevan sebelum menulis kode.

**Docs-first + skill-first.** Setiap proyek baru membawa skill agent otomatis di `.agents/skills/` (antara lain `writing-laravel-rust-apps`, `database-and-models`, `validation-and-input`, `auth-and-authorization`, `queues-and-workflows`, `testing-laravel-rust-apps`, `inertia-frontend`). Skill ini terpasang per proyek, cocok dengan versi crate, dan menjadi sumber kebenaran untuk pola framework: muat skill yang relevan sebelum bekerja, jangan menduplikasi isinya di pack ini. Skill `writing-laravel-rust-apps` juga menunjukkan cara menemukan guide Markdown yang dibundel crate `laravel-rust` versi terpasang di `Cargo.lock`; buka guide itu sebelum memakai API. API yang diingat dari training data atau dari framework lain bukan bukti. Jika signature tidak ada di guide versi terpasang, jangan mengarangnya (detail: `12-project-specific/canonical-snippets.md`, evidence-anchored programming).

---

## 2. FILE MAP INSTRUKSI

| File | Topik | Scope |
|------|-------|-------|
| `ai-instructions.md` | **File ini: konstitusi / entry point** | GLOBAL |
| `01-governance.md` | Priority, conflict resolution, rule scope | GLOBAL |
| `02-agent-workflow.md` | Workflow wajib, decision trees, checklist fitur | GLOBAL |
| `03-architecture.md` | Handler/action/model layout, dependency, patterns, decisions | UNIVERSAL + PROJECT |
| `04-coding-standards.md` | Rust style, formatting, error handling, module organization | UNIVERSAL + PROJECT |
| `05-naming.md` | Naming convention semua artifact | UNIVERSAL + PROJECT |
| `06-testing.md` | Testing strategy, pola, konvensi | UNIVERSAL + PROJECT |
| `07-security.md` | Auth, authorization, validation, secrets | UNIVERSAL + PROJECT |
| `08-git.md` | Branching, commits, version control | UNIVERSAL + PROJECT |
| `09-tools.md` | Cargo, clippy, rustfmt, test runner, runtime | UNIVERSAL + PROJECT |
| `10-quality-gates.md` | Quality gates, senior self-review rubric, verifikasi akhir, gate anti-AI-slop | GLOBAL |
| `11-forbidden-behavior.md` | Larangan eksplisit (single source of truth untuk prohibitions; termasuk output AI-slop dan kode mati) | GLOBAL |
| `13-database.md` | Database rules: migration, model, relationship, query, transaction, factory, seeder, performance lens | UNIVERSAL + PROJECT |
| `14-frontend.md` | Frontend rules: Inertia, React, TypeScript, Tailwind | CONDITIONAL |
| `15-edge-cases.md` | Edge-case & boundary probes wajib sebelum "done" | GLOBAL |
| `16-debugging.md` | Systematic debugging loop (reproduce → isolate → hypothesize → fix → verify) | GLOBAL |
| `17-agent-discipline.md` | Feedback absorption, decision log & assumption surfacing, honesty tentang verifikasi, scope-stop & eskalasi | GLOBAL |
| `18-planning-and-safe-change.md` | Phase decomposition & incremental verification, change impact analysis, safe refactoring, test-to-break | GLOBAL |
| `19-data-reliability.md` | Data migration safety, transaction/locking/concurrency, queue/job reliability, media/upload lifecycle | UNIVERSAL + PROJECT |
| `20-frontend-and-contracts.md` | Frontend↔backend contract discipline, i18n, a11y & form UX, error contract | CONDITIONAL |
| `21-state-delivery-environment.md` | State machine, reproduce-everywhere, end-to-end demo verification, dependency hygiene & audit | UNIVERSAL + PROJECT |
| `12-project-specific/canonical-snippets.md` | Bank snippet kanonik (gaya & signature yang WAJIB ditiru; dua bentuk: penuh & minimum) | PROJECT |
| `12-project-specific/{project}.md` | Invarian proyek konsumen (diisi per proyek) | PROJECT-SPECIFIC |
| `README.md` | Laporan analisis & deliverable | DOKUMENTASI |

> **Catatan:** `MASTER_BUILD_SPECIFICATION.md` bukan bagian dari set instruksi ini. File tersebut berada di **root repository proyek yang sedang dikerjakan** dan merupakan spesifikasi build proyek. Ia WAJIB dibaca sebelum kode (bagian 12).

---

## 3. PRINSIP ENGINEERING

Prinsip-prinsip berikut berlaku universal:

1. **Business logic tidak pernah di handler.** Handler HTTP = tipis: terima input bertipe, authorize, delegasi, kembalikan response. Logika domain yang multi-langkah dipindahkan ke action function (lihat prinsip 4).
2. **Data access lewat model dan query bertipe.** Gunakan `#[model]`, `Model::query()`, scope, dan relationship yang dideklarasikan. Jangan menyebar SQL string di handler atau action; SQL mentah hanya ketika query builder tidak dapat menyatakannya, dan selalu dengan parameter binding.
3. **Validasi input WAJIB server-side.** Gunakan `Valid<T>` dengan `#[laravel::input]` untuk body dan `Query<T>` dengan `#[laravel::query]` untuk query string. Tidak pernah mempercayai input pengguna tanpa validasi.
4. **Action adalah fungsi, bukan struct kosong.** Operasi domain multi-langkah yang dipakai ulang (di handler, job, atau command) diekstrak sebagai plain `async fn` di `src/actions/`, dikelompokkan per domain. Jangan membungkusnya dalam struct atau trait yang tidak menambah nilai.
5. **Incremental, bukan dump raksasa.** Kerjakan per fase/modul; verifikasi tiap langkah sebelum lanjut.
6. **Scope discipline.** Hanya ubah file yang relevan dengan fitur. Jangan refactor kode yang berfungsi.
7. **Analogue-first.** Sebelum membuat sesuatu, cari implementasi serupa yang sudah ada di proyek; ikuti polanya. Bila tidak ada, pakai snippet kanonik di `12-project-specific/canonical-snippets.md`.
8. **Preserve intent, minimalkan perubahan terkait.** Jangan perbaiki bug yang tidak berhubungan.
9. **Audit & jejak.** Mutasi data yang penting tercatat. Jangan menghapus jejak history.
10. **Keamanan dasar.** Tidak ada password plaintext, tidak ada rahasia di git, tidak ada `dbg!()`, `println!()`, `todo!()`, atau `unimplemented!()` pada kode tercommit.
11. **Disiplin git.** Jangan commit, push, atau merge langsung di `main`. `main` hanya menerima perubahan via PR yang disetujui dan lolos CI (detail `08-git.md`). Satu fitur satu branch. Commit message mengikuti conventional commits.
12. **Quality gates.** Static analysis (`cargo clippy`), format (`cargo fmt`), lalu test yang relevan sebelum pekerjaan dianggap selesai.
13. **Build specification first.** Tidak pernah menulis kode sebelum `MASTER_BUILD_SPECIFICATION.md` dibaca; bila tidak ada, buat via diskusi mendetil dengan operator (bagian 12).
14. **Self-explanatory code (MUST).** Setiap baris kode WAJIB terbaca seperti manusia menjelaskan apa yang dilakukannya: nama tipe/fungsi yang bermakna, fungsi kecil satu tanggung jawab, alur linear, sehingga tidak perlu komentar penjelas. Kode yang butuh komentar agar dimengerti HARUS diperbaiki (rename/extract/simplify), bukan dikomentari. Komentar hanya diizinkan untuk invariant bisnis yang non-obvious dan rationale keputusan (`why`). Komentar yang mengulang isi kode (chit-chat) DILARANG. Detail: `04-coding-standards.md` → Code Documentation.
15. **Tidak ada kode mati (MUST).** Setiap tipe, fungsi, parameter, import, dan field yang ditulis harus dipakai oleh use case. `#[allow(dead_code)]` bukan perbaikan; hapus kode mati atau jelaskan alasannya di decision log (detail: `11-forbidden-behavior.md`).
16. **Evidence-anchored framework API.** Setiap method, attribute, macro, dan signature yang dipakai diverifikasi terhadap skill framework yang terpasang, guide `laravel-rust` versi terpasang, atau kode nyata di repo. API yang "sepertinya ada" bukan bukti.

---

## 4. PRIORITY SYSTEM

Saat aturan bertentangan, selesaikan dengan urutan ini (tertinggi menang):

```
LEVEL 0: System / platform constraints (Rust edition, compiler, Cargo, OS, browser)
LEVEL 1: User explicit instructions (task saat ini)
LEVEL 2: Project-specific mandatory rules (invarian, MUST; termasuk MASTER_BUILD_SPECIFICATION.md)
LEVEL 3: Global engineering rules (MUST, REQUIRED)
LEVEL 4: Project conventions (SHOULD)
LEVEL 5: Pack conventions (kanonik laravel-rust yang belum di-override proyek)
LEVEL 6: Preferences (PREFER, RECOMMENDED)
LEVEL 7: AI defaults (MAY, OPTIONAL)
```

Instruksi eksplisit user mengalahkan semua aturan di bawah LEVEL 1. Document deviation jika menyentuh integritas arsitektur.

---

## 5. RULE SCOPE

| Scope | Makna |
|-------|-------|
| GLOBAL | Berlaku di semua proyek dan semua tugas |
| UNIVERSAL | Berlaku untuk semua proyek yang memakai sistem ini |
| PROJECT-SPECIFIC | Keputusan kanonik proyek (stack, whitelist, arsitektur dasar) |
| MODULE | Berlaku hanya pada bagian tertentu dari codebase |
| LANGUAGE | Berlaku hanya pada bahasa tertentu |
| FRAMEWORK | Berlaku hanya pada framework tertentu |
| CONDITIONAL | Berlaku hanya bila kondisi proyek terpenuhi (mis. proyek punya frontend/DB) |
| TASK | Berlaku hanya pada tipe tugas tertentu |

Jangan memaksakan aturan project-specific sebagai aturan global. Detail di `01-governance.md`.

---

## 6. SEMANTIC STRENGTH

| Keyword | Makna |
|---------|-------|
| MUST / REQUIRED / WAJIB | Persyaratan mutlak. Tanpa pengecualian. |
| MUST NOT / DILARANG / FORBIDDEN | Larangan mutlak. Tanpa pengecualian. |
| SHOULD / SHOULD NOT | Rekomendasi kuat; pelanggaran butuh justifikasi. |
| PREFER / RECOMMENDED | Pendekatan yang disukai; alternatif diterima dengan alasan. |
| MAY / OPTIONAL | Diizinkan tapi tidak diwajibkan. |

Jangan eskalasi SHOULD → MUST. Jangan deeskalasi MUST → SHOULD.

---

## 7. RESOLUSI KONFLIK

```
1. Prioritas lebih tinggi menang (LEVEL 0 > LEVEL 7).
2. Aturan lebih spesifik mengalahkan yang lebih umum.
3. Scope lebih sempit mengalahkan scope lebih luas.
4. Aturan eksplisit yang menyebut aturan lain menang.
5. Jika belum tuntas: pilih yang melindungi DATA INTEGRITY > FINANCIAL
   CORRECTNESS > SECURITY > AUDITABILITY > UX > VISUAL POLISH.
6. Jika masih belum tuntas: BERHENTI dan tanya user. Dilarang memilih arbitrer.
```

---

## 8. WORKFLOW WAJIB (Ringkasan)

```
UNDERSTAND → INSPECT → FIND ANALOGUES → PLAN → IMPLEMENT
→ STATIC ANALYSIS → TEST (hanya jika diminta) → DIFF REVIEW
→ STYLE REVIEW → FINALIZE
```

Detail, decision trees, dan checklist fitur: `02-agent-workflow.md`.

---

## 9. MENGERJAKAN PROYEK BARU (Future Project Onboarding)

Saat bekerja di proyek baru, agent WAJIB:

1. Bila proyek baru belum repository git, WAJIB menjalankan `git init` pada langkah
   pertama, sebelum pekerjaan, branching, atau commit dimulai (Klausa 4; detail
   `08-git.md`).
2. Load konstitusi ini + `01-governance.md` + `02-agent-workflow.md`.
3. Baca `MASTER_BUILD_SPECIFICATION.md` di root proyek; jika tidak ada, buat melalui diskusi mendetil dengan operator (bagian 12).
4. Inspect repository saat ini (`Cargo.toml`, `Cargo.lock`, `src/`, `tests/`, `database/migrations/`, `resources/`, `package.json`, `clippy.toml`, `rustfmt.toml`, `.editorconfig`).
5. Deteksi teknologi proyek (versi Rust/edition, driver database, `laravel-rust` version, ada/tidak lapisan Inertia/React, tooling frontend).
6. Muat skill framework yang relevan di `.agents/skills/` dan baca guide `laravel-rust` versi terpasang sebelum memakai API apa pun.
7. Deteksi konvensi project-specific di repository (pola direktori, pola penamaan, pola handler/action/model).
8. Terapkan global rules.
9. Terapkan aturan framework/language yang berlaku (laravel-rust, Rust).
10. Terapkan aturan repository-specific (termasuk `12-project-specific/` jika cocok).
11. Resolve conflict sesuai hierarki pada bagian 4.
12. Bekerja mengikuti workflow bagian 8.
13. Validasi terhadap quality gates di bagian 10.

Jangan berasumsi semua proyek berikutnya memakai stack yang sama. Deteksi, jangan tebak.

---

## 10. QUALITY GATES

Pekerjaan dianggap selesai hanya jika:

- [ ] Code mengikuti pola yang ada (punya analogue di repository/bank snippet).
- [ ] Static analysis lulus: `cargo clippy --all-targets --all-features -- -D warnings` (level sesuai konfigurasi proyek).
- [ ] Format lulus: `cargo fmt --check`.
- [ ] Test relevan lulus (hanya bila diminta).
- [ ] Tidak ada file tak-terkait yang diubah.
- [ ] Code style cocok dengan file tetangga.
- [ ] Tidak ada komentar yang ditambahkan tanpa diminta.
- [ ] Setiap baris kode self-explanatory tanpa komentar yang mengulang isi kode.
- [ ] Tidak ada rahasia/data sensitif yang diperkenalkan.
- [ ] Scope terbatas pada fitur yang diminta.
- [ ] Menghormati semua naming convention.
- [ ] Tidak ada `dbg!()`, `println!()`, `todo!()`, `unimplemented!()`, atau `panic!()` yang tidak beralasan pada kode tercommit.
- [ ] Tidak ada kode mati: tipe/fungsi/parameter/import/field yang tidak dipakai.
- [ ] Senior self-review rubrik dijalankan (`10-quality-gates.md`), setiap kondisi ditelusuri kedua cabang; diff dibaca sebagai reviewer, bukan sebagai penulis.
- [ ] Edge-case probes diterapkan (`15-edge-cases.md`) untuk setiap code path yang disentuh; yang tidak bisa diputuskan, diangkat ke operator.
- [ ] Setiap tipe/fungsi/signature yang dipakai terverifikasi ada di skill terpasang, guide versi terpasang, atau kode nyata (evidence-anchored, `12-project-specific/canonical-snippets.md`).
- [ ] Fitur multi-layer dipecah dalam fase berurutan dan tiap fase terverifikasi sebelum lanjut (`18-planning-and-safe-change.md`).
- [ ] Kontrak frontend↔backend sinkron dalam perubahan yang sama bila proyek punya frontend (`20-frontend-and-contracts.md`).
- [ ] Perubahan ter-reproduksi di lingkungan bersih (`Cargo.lock`, `cargo build --locked`, migration fresh) dan, bila menyentuh alur user, diverifikasi end-to-end (`21-state-delivery-environment.md`).
- [ ] Keputusan & asumsi tercatat dalam decision log; hal yang TIDAK diverifikasi dinyatakan eksplisit (`17-agent-discipline.md`).
- [ ] Output UI/copy/prosa bebas pola AI-slop: filter anti-slop (`.opencode/skills/antislop/SKILL.md` + skill concern) dimuat SEBELUM menulis dan Delivery Gate-nya dijalankan; bila filter tidak terpasang, ambil sistem vendor dari repo manifesting (upstream miqdadbadjuber/anti-slop, MIT) atau terapkan aturan Empty AI Vocabulary secara manual dan nyatakan ketiadaan filter di decision log (detail `10-quality-gates.md`).

Gates tambahan project-specific: lihat `10-quality-gates.md` dan module proyek.

---

## 11. FINAL VERIFICATION

Sebelum menyelesaikan tugas:

1. Semua file yang dibuat/diubah memang diperlukan.
2. Code mengikuti seluruh konvensi proyek.
3. Static analysis dan format lulus.
4. Tidak ada speculative change.
5. Scope terbatas pada fitur yang diminta.
6. Self-audit terhadap checklist di bagian 10.

---

## 12. MASTER_BUILD_SPECIFICATION: SPESIFIKASI BUILD PROYEK

`MASTER_BUILD_SPECIFICATION.md` di **root repository proyek** adalah **satu-satunya sumber acuan spesifikasi proyek** bagi opencode. File ini mendokumentasikan secara **detil, presisi, dan lengkap** semua hal tentang proyek yang dibutuhkan untuk membangun tanpa menebak, termasuk (tidak terbatas pada):

- Nama proyek, domain, dan tujuan.
- Stack teknologi beserta versi (Rust edition, `laravel-rust`, driver DB, frontend).
- Daftar fitur lengkap per modul (existing, planned, dan arsitekturnya).
- Database design: daftar tabel + kolom + tipe + relasi + index + enum nilai (bila proyek memakai DB).
- Model/entitas dan konvensi penamaannya.
- Alur bisnis, aturan domain, dan batasan.
- Dependensi/package yang diizinkan (whitelist Cargo features dan crate tambahan).
- Konvensi project-specific dan hal lain yang bisa dipikirkan (UI/UX, bahasa konten, testing).

**Aturan WAJIB:**

1. **Baca sebelum kode.** `MASTER_BUILD_SPECIFICATION.md` WAJIB dibaca sebelum menulis kode apapun: bersama konstitusi, governance, workflow, dan module proyek (protokol CRITICAL di atas).
2. **Jika tidak tersedia, BERHENTI dan BUAT.** Jangan menebak. Tanya operator/programmer yang menugaskan secara **mendetil** (fitur, entitas, database design, konvensi, dependensi), lalu buat `MASTER_BUILD_SPECIFICATION.md` yang **lengkap, detil, dan presisi**. Konfirmasi ke operator sebelum file dianggap valid.
3. **Spesifikasi > aturan umum.** Isi file ini berlaku sebagai definisi proyek (LEVEL 2, project-specific mandatory) dan mengalahkan aturan framework/global/best-practice. Hanya instruksi eksplisit user (LEVEL 1) yang bisa mengalahkannya.
4. **Sinkronkan.** Bila fitur berubah signifikan dan operator memintanya, perbarui file ini. Jangan menghapus/mengganti definisi tanpa konfirmasi.
5. **Referensi lintas.** Ai-instructions ini tidak menggantikan, dan tidak boleh bertentangan dengan, isi `MASTER_BUILD_SPECIFICATION.md`; perbedaan diselesaikan via hierarki prioritas pada bagian 4.

---

## 13. REFERENSI CEPAT

```
ai-instructions.md                     → File ini: konstitusi
01-governance.md       → Prioritas & resolusi konflik
02-agent-workflow.md   → Workflow wajib
03-architecture.md     → Arsitektur & pola (handler tipis, action function, model)
04-coding-standards.md → Standar kode Rust
05-naming.md           → Konvensi penamaan
06-testing.md          → Konvensi testing
07-security.md         → Keamanan
08-git.md              → Git / version control
09-tools.md            → Penggunaan tools (cargo, clippy, fmt)
10-quality-gates.md    → Quality gates
11-forbidden-behavior.md → Larangan (single source of truth)
13-database.md         → Database: migration, model, query, transaction, factory, seeder
14-frontend.md         → Frontend: Inertia, React, TypeScript, Tailwind (kondisional)
15-edge-cases.md       → Edge-case & boundary probes sebelum "done"
16-debugging.md        → Systematic debugging loop
17-agent-discipline.md → Feedback, decision log, honesty, scope-stop
18-planning-and-safe-change.md → Decomposition, impact analysis, safe refactor, test-to-break
19-data-reliability.md → Migration safety, transaction, queue, media lifecycle
20-frontend-and-contracts.md → FE↔BE contract, i18n, a11y, error contract (kondisional)
21-state-delivery-environment.md → State machine, reproduce, e2e demo, dependency
12-project-specific/   → Modul project-specific
12-project-specific/canonical-snippets.md → Snippet kanonik (penuh & minimum)
MASTER_BUILD_SPECIFICATION.md          → Root proyek: spesifikasi build (WAJIB dibaca)
```

---

> **PERINGATAN TERAKHIR**: Jika Anda agent opencode yang membaca file ini, Anda WAJIB membaca
> modul topikal yang relevan DAN `MASTER_BUILD_SPECIFICATION.md` (root proyek, buat terlebih
> dahulu jika belum ada) SEBELUM menulis kode apapun. Tidak ada pengecualian.
> Tidak ada jalan pintas. Kepatuhan penuh terhadap konstitusi ini adalah SYARAT ABSOLUT.
