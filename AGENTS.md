# Agent instructions

id_vagent is one small tool in its own repository: a crate (`id_vagent`,
binary `vagent`) and a flake (package, overlay, checks). It is part of a set of
`id_v*` tools kept on each other's latest releases by
[equilibrium](https://github.com/Industrial/equilibrium).

`vagent run --slot N --branch B` runs one agent session in slot N's microVM.
The slots themselves (the microvm.nix guests, their egress proxies, the
sandboxed VMMs) are declared by the consumer, for now nixos-dotfiles'
`features/ai/agent-vm`. This repository has no NixOS module yet.

## Layout

| Path | What |
|------|------|
| `src/common.vlt` | The error type |
| `src/plan.vlt` | The pure core: session ids, validation, paths, every command line |
| `src/cli.vlt` | Options, defaults and `USAGE` |
| `src/world.vlt` | The capability (run, read, write, private dirs, env, clock, output), live and scripted |
| `src/app.vlt` | The program as one acquire/use/release; `main_code` |
| `src/lib.rs`, `src/main.rs` | `include!`s of the generated Rust, and the entry point |
| `tests/vlt/binary.vlt` | The binary on `--help` and a usage error (nothing past parsing) |
| `tests/suite.rs` | `include!`s of the compiled `tests/vlt` |
| `build.rs` | Compiles `src/*.vlt` into `OUT_DIR` and `tests/vlt/*.vlt` into `OUT_DIR/tests` |
| `coverage.toml` | `min = N`, the coverage gate's minimum; nothing else is allowed in it |
| `nix/package.nix` | The package, from `Cargo.lock` alone (no generated Cargo.nix) |
| `devenv.nix` | The development environment; `flake.nix` never imports it |

## Commands

Run everything through devenv; nothing else is assumed on PATH.

```sh
devenv shell -- check       # fmt, clippy -D warnings, tests, cargo package
devenv shell -- check-nix   # alejandra, nix flake check (the package with its tests)
devenv shell -- coverage    # cargo llvm-cov, then id_vcov check against coverage.toml
devenv test                 # both: the CI gate
```

## Coverage

Line coverage of the `.vlt` source is gated in CI (the `coverage` job, run by
[id_vcov](https://github.com/Industrial/id_vcov) at the pin of flake.nix's
`id_vcov` input) at the ratchet value in `coverage.toml` (`min = N`, nothing else).
There are no exclusions and none may be added: no ignore comments, no exclude list,
no path filter. A path without a test seam gets a capability with a live and an
in-memory implementation, not an exception. The value may only rise.

## Rules

- Source is Voltaic (`.vlt`) on id_effect. Do not add hand-written Rust beyond
  the `include!`s, and no hand-rolled threads, loops or retries: use id_effect's
  effects and resources.
- Voltaic and id_effect are pinned exactly (`=x.y.z`). Bump them deliberately and
  run the full gate.
- `Cargo.lock` is committed and is what Nix builds from. After any dependency
  change, `cargo metadata` (or a build) updates it; never hand-edit it.
- Behaviour changes need a test in the `.vlt` file they touch. Tests run against
  the scripted world; the live one only in a scratch directory and with harmless
  commands (`true`, `false`, `echo`). Nothing in the test suite may start a VM,
  ssh or systemctl.
- Every external program is an option (`--systemctl`, `--ssh`, `--ssh-keygen`,
  `--ssh-proxy`, `--git`, `--cp`) so a host can pass absolute paths. Keep it so.
- Keep the binary name `vagent`: hosts, wrappers and docs depend on it.
- Teardown runs however a session ends (failure, Ctrl-C, a panic): stop the VM,
  copy the transcripts, delete the key. Never move work out of the release step.
- Commits are conventional (`feat:`, `fix:`, `chore:` …): equilibrium picks the
  next release version from them.

## Releases

A tag `vX.Y.Z` is a release. equilibrium cuts them: after its own work merges, it
opens a release pull request (`chore(release): vX.Y.Z`: Cargo.toml's version,
Cargo.lock, CHANGELOG.md), and once that merges it pushes the tag. `publish.yml`
then checks the tag against Cargo.toml's version, creates the GitHub Release,
attaches the binary, .crate and SBOM, and publishes to crates.io. Tags are not
signed. Flake consumers pin the tag (`github:Industrial/id_vagent/vX.Y.Z`), and
equilibrium moves that pin.
