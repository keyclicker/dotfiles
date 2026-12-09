---
name: rust
description: Use whenever you build, check, test or run Rust, meaning
  any `cargo` command in any project. Read it before the first one.
  How to build without freezing the machine or filling the disk.
---

# Rust

Rust builds are the heaviest work agents do. Several agents building
at once can use all the CPU and memory and freeze the machine, and
each build can leave gigabytes of output behind.

## Use plain `cargo`

Run `cargo check`, `cargo test`, `cargo clippy` and so on, with no
extra setup.

Some machines have mbx installed (`MACHINE.md` says so). There,
`cargo` already runs through it, and mbx does three things:

- Shares one build cache between all worktrees, so a new worktree
  doesn't rebuild everything.
- Limits how many compilers run at once across the whole machine.
- Deletes old build output by itself.

This stops working if a build goes around mbx. Don't use any of
these:

| Don't use                          | What goes wrong                 |
| ---------------------------------- | ------------------------------- |
| `RUSTC_WRAPPER`, sccache           | mbx turns its cache off         |
| `CARGO_TARGET_DIR`, `--target-dir` | the output is not removed with  |
|                                    | the worktree                    |
| `/usr/bin/cargo`, `nix shell`'s    | the build skips mbx and ignores |
| `cargo`, any `cargo` by full path  | the project's `rust-toolchain`  |

## Build only what you need

Pick the cheapest command that answers the question:

- `cargo check` or `cargo clippy` instead of `cargo build`, when you
  only need to know that the code compiles.
- `-p <crate>` instead of `--workspace`, when you changed one crate.
- A debug build instead of `--release`, unless you measure speed.

## Don't run many test suites at once

mbx limits compilers, but not running tests. Several full
`cargo test` runs in different worktrees at the same time can still
overload the machine. Run the tests of the crate you changed, or use
a test filter, or wait for the other run to finish.

## Put a time limit on heavy runs

A benchmark, a bisect, or many builds started at once on purpose
must have a hard `timeout`, and a condition that stops it early if
the machine starts swapping.

## When something goes wrong

- The build is slow or the cache doesn't hit: run
  `mbx explain --last`. It names the cause. Don't run `cargo clean`.
- The result looks stale or wrong: run the same command once with
  `MBX_DISABLE=1`. If that fixes it, mbx is at fault: tell the user.
- You are done with a worktree: remove it. mbx then deletes its
  build output.
