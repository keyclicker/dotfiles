---
name: rust
description: Use whenever you build, check, test or run Rust, meaning
  any `cargo` command in any project. Read it before the first one.
  How to build without freezing the machine or filling the disk.
---

# Rust

Rust builds are the heaviest thing agents do. A few careless ones at
once freeze the whole machine. So build like someone else is using
it too. Someone is: me, and ten other agents.

## Just run `cargo`

Plain `cargo check`, `cargo test`, `cargo clippy`. Nothing clever.

On a machine with mbx (see `MACHINE.md`) `cargo` is already wrapped:

- one build cache, shared by all worktrees
- one limit on compilers for the whole machine
- a `target/` that cleans up after itself

It only works if you don't go around it. Leave these alone:

| Don't touch                        | Because                         |
| ---------------------------------- | ------------------------------- |
| `RUSTC_WRAPPER`, sccache           | it turns the cache off          |
| `CARGO_TARGET_DIR`, `--target-dir` | that output outlives the        |
|                                    | worktree                        |
| `CARGO_INCREMENTAL`                | mbx already manages it          |
| `/usr/bin/cargo`, `nix shell`'s    | it skips the cache and the      |
| `cargo`, any `cargo` by full path  | project's pinned toolchain      |

## Build less

Ask the cheapest question that answers yours:

- `check` or `clippy` before `build`
- `-p <crate>` before `--workspace`
- debug before `--release`

## Tests are the dangerous part

Compiles are throttled. Test runs are not. Don't run full test
suites in several worktrees at once: pick a crate, a test filter, or
wait your turn.

## Heavy runs get a leash

Benchmarks, bisects, "let's build it eight times": always with a
hard `timeout` and a condition to abort. An hour of swap thrashing
is not a result.

## When something is off

- Slow build or no cache hits: ask `mbx explain --last`. Don't
  `cargo clean`.
- Stale or weird result: run it once with `MBX_DISABLE=1`, then tell
  me. mbx is young.
- Done with a worktree: remove it. Its build output goes with it.
