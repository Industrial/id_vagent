# Changelog

## 0.2.8

### Fixes and other changes

- chore(deps): bump 3 dependencies to their latest releases (#27) (16f1a18)

## 0.2.7

### Fixes and other changes

- chore(deps): bump 3 dependencies to their latest releases (#24) (35ae8e8)

## 0.2.6

### Fixes and other changes

- chore(deps): bump 3 dependencies to their latest releases (#21) (b0a4936)

## 0.2.5

### Fixes and other changes

- chore(deps): bump id_vcov to v0.2.1 (#18) (cce563b)

## 0.2.4

### Fixes and other changes

- fix(deps): back to id_effect 0.13.0 (#15) (7acf4f0)

## 0.2.3

### Fixes and other changes

- chore(deps): bump id_vcov to v0.2.0 (#13) (eb77428)

## 0.2.2

### Fixes and other changes

- chore(deps): bump 3 dependencies to their latest releases (#10) (9ca4422)
- test: cover the live host, the program and the binary; raise the coverage gate to 95 (#8) (dcca551)
- ci: gate .vlt line coverage with id_vcov at the 75% baseline (#7) (c6e204a)

## 0.2.1

- Teardown now creates the transcripts directory (`create_dir_all`, 0700)
  before it copies the transcripts out, and reports a failed copy on stderr
  instead of ignoring it. Before this, a host without
  `~/.local/state/vagent/transcripts` never got any transcripts (#4).

## 0.2.0

- Each session gets a fresh random bearer for the host's LLM gateway
  (Industrial/id_vgateway): `CLAUDE_CODE_OAUTH_TOKEN` in the guest's
  `session.env`, and the same value in the slot's `session/llm.token`, which
  the gateway reads. Teardown empties it, so the gateway refuses it from then
  on. The operator's Anthropic login never enters a guest.
- `--tty` gives `--command` a terminal, so a program can drive the real
  interactive `claude` in the guest through vagent's stdio (id_vpilot).
- `--input NAME=PATH` (repeatable) copies a host file into the session's
  inputs (the guest's `/work/.session/NAME`).
- `--info FILE` writes the session's id, slot, state directory, share and
  transcripts directory as JSON once the slot is ready.

## 0.1.0

- vagent moves out of nixos-dotfiles (`rust/tools/vagent`) into its own
  repository, with its history. The crate is `id_vagent`; the binary is still
  `vagent`, with the same options and behaviour.
- The flake has `packages.<system>.default`, `overlays.default`
  (`pkgs.id_vagent`) and `checks.package` (the package with its tests).
