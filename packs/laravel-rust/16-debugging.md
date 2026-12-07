# SYSTEMATIC DEBUGGING: Method Over Guesswork

Debugging is a skill, not an itch to scratch. Even opencode agents produce their worst regressions by
"fixing" a bug they did not actually reproduce. Follow the loop below for every bug. Drift costs
more time than the loop.

> [!IMPORTANT]
> A bug is only understood when it is **reproduced first**. Any change made before a reliable
> reproduction is a guess, and guesses get shipped as regressions (see `11-forbidden-behavior.md`
> : refactoring/fixing unrelated to the task is forbidden; a wrong "fix" is still a change).

---

## The Debugging Loop

1. **Reproduce**: get the smallest, deterministic trigger. Exact input, exact state, exact
   request. If you cannot reproduce, you are not debugging, you are guessing. Reproduce faster:
   a feature test that encodes the bug is the best reproduction.
2. **Isolate**: bisect. Narrow the failing input (binary search on payload/params), read the query
   log / stack trace (`09-tools.md`), and compare a working vs failing case. Find the **first**
   broken link, not the loudest symptom.
3. **Hypothesize**, before changing anything, state one falsifiable hypothesis: *"X returns Y
   at this step, and if I verify it the path changes."* Then verify that single point.
4. **Fix minimally**: apply the smallest change that the hypothesis predicts. No collateral
   editing, no refactoring, no "while I'm here".
5. **Verify regression**: run the reproduction again (now green), then run the tests around the
   touched area. "It works on the happy path" is not confirmation: re-run the failing scenario
   from step 1.

## If the Fix Doesn't Work

- **Revert it.** A change that does not clear the reproduction is noise, not progress.
- Adjust the hypothesis: the previous one was falsified; do not stack a workaround on top of an
  unconfirmed cause.
- A "fix" that merely chooses a different error, or that you cannot explain, is not a fix.

---

## Facts Over Guesses

- **Read the actual code path before editing**: trace the call from route to handler to model to
  SQL; do not pattern-match from memory of similar APIs. The installed guide is the reference for
  framework behavior.
- **Verify with data, not vibes**: inspect bound parameters and executed queries, cache keys,
  database state, and the real request/response. State what the data actually is before reasoning
  about why.
- **Check the environment**: `.env`/config/cache holding stale values, a wrong database URL, a
  queue worker on the wrong connection. Often the code is right and the environment is wrong.
- **Temporary instrumentation**: add `dbg!()` or a `tracing` event only to observe, only around
  the isolated suspect, and **remove it before finishing** (`dbg!()`/`println!()` is a style
  violation in committed code: `04-coding-standards.md`, `11-forbidden-behavior.md`).
- **Read the error**: the compiler and `clippy` point at the real type or ownership problem; a
  runtime error's first meaningful frame is usually closer to the cause than the last one.
  Run with `RUST_BACKTRACE=1` when a panic needs context.

---

## Root-Cause Classes to Check First (Laravel for Rust)

| Symptom | Prime suspect | Check |
|---------|---------------|-------|
| Saved/updated value is wrong or missing | field absent from the model or input struct, `update!` not applied, an `Option` defaulted away | read the model fields and the installed `models`/`queries` guides |
| Unique or foreign-key violation | boundary validation missing, or a migration constraint is absent | `15-edge-cases.md` probes + the migration |
| Slow page, many queries | N+1, no pagination | query log (`db::listen`) + `13-database.md` |
| 404 on a route with an id | route model binding vs a scope mismatch, explicit soft-delete filter | route binding + the query scope |
| Relation is `None` "out of nowhere" | missing eager load, foreign key not set | `with`/`load` vs loop access |
| Frontend bug but API correct | serde rename, Inertia prop name, date serialization | `14-frontend.md`, `20-frontend-and-contracts.md` |
| Nothing in a module runs, no compiler error | the module is not declared in `src/lib.rs` or its `mod.rs` | the `mod` lines |
| Everything broke after one change | circular module dependency, wrong branch, an unmerged file | the last diff, not the symptom |

---

## Debugging Tools (per `09-tools.md`)

- `cargo check` for a fast type-level pass before a full run.
- `cargo test <name>` with the failing case encoded, the fastest reproduction.
- Runtime logs and `tracing` (read-only) for the failing request.
- The query log (`db::listen`) when the suspicion is data access.
- `RUST_BACKTRACE=1` when a panic hides the call path.

Never ship debug output.

---

## Forbidden During Debugging

- ❌ Adding `dbg!()`/`println!()` to committed code (`11-forbidden-behavior.md`).
- ❌ "Fixing" without reproduction (shotgun edits).
- ❌ Swallowing the error to make the test green (`let _ =`, `.ok()`, empty `if let Ok(..)`).
- ❌ Refactoring unrelated code while hunting the bug.
- ❌ Changing the test to match the buggy behavior instead of fixing the code.

---

## When to Escalate

If you cannot reach a confirmed hypothesis within a reasonable number of iterations, **stop and
summarize to the operator**: the reproduction, what was ruled out, and the current best
hypothesis, with evidence, not guesses. Ask before continuing. Escalation is discipline, not
failure.
