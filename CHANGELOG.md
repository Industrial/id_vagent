# Changelog

## 0.1.0

- vagent moves out of nixos-dotfiles (`rust/tools/vagent`) into its own
  repository, with its history. The crate is `id_vagent`; the binary is still
  `vagent`, with the same options and behaviour.
- The flake has `packages.<system>.default`, `overlays.default`
  (`pkgs.id_vagent`) and `checks.package` (the package with its tests).
