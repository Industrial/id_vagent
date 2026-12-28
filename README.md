# id_vagent

One microVM per agent session. `vagent run --slot N --branch B`:

1. writes the session's inputs into slot N (an `authorized_keys` with a key pair
   made for this session alone, a `session.env`: branch, base, repository,
   git identity and `CLAUDE_CODE_OAUTH_TOKEN`, a random bearer for the host's
   LLM gateway; the same bearer in `llm.token`, which the gateway reads and the
   guest never sees; and each `--input NAME=PATH` as `/work/.session/NAME`);
2. starts the slot's VM (`microvm-agent-N.service`) and waits for the guest's
   readiness over vsock;
3. attaches your terminal with ssh over the slot's vsock socket (or runs
   `--command CMD`), and with `--export` pushes the branch the guest bundled to
   `agent/<session>` from the host;
4. however that ended (failure, Ctrl-C, a panic): stops the VM, empties
   `llm.token` (the gateway refuses the bearer from then on), copies the
   Claude Code transcripts to `~/.local/state/vagent/transcripts/<session>/`
   (making that directory, 0700, if it is not there; a failed copy is reported)
   and deletes the key.

For a program that drives the session (vpilot): `--tty` gives `--command` a
terminal (so `--command claude` is the real interactive TUI on vagent's stdio),
and `--info FILE` writes `{"id","slot","state","work","transcripts","branch"}`
once the slot is ready.

The agent never holds the operator's Anthropic login either: the bearer is good
only at the slot's gateway and only for this session.

The agent never holds the host's ssh keys, GitHub logins or Nix daemon: it has
the guest, and the host decides what leaves it.

Written in [Voltaic](https://github.com/Industrial/voltaic) on
[id_effect](https://github.com/Industrial/id_effect): the plan (`src/plan.vlt`)
is pure, the machine is behind one capability (`src/world.vlt`), and the
program is one acquire/use/release (`src/app.vlt`), tested against a scripted
world.

## Slots

vagent drives slots; it does not declare them. A slot `agent-N` is a
microvm.nix guest with its own uid, a state directory
`/var/lib/microvm-host/agent-N` holding `notify.vsock`, and a unit
`microvm-agent-N.service` the operator may start and stop through polkit.
[nixos-dotfiles](https://github.com/Industrial/nixos-dotfiles)'
`features/ai/agent-vm` is the reference consumer. A NixOS module for the slots
in this repository is planned.

## NixOS

```nix
{
  inputs.id_vagent = {
    url = "github:Industrial/id_vagent/v0.1.0";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
```

Then `id_vagent.packages.${system}.default`, or `overlays.default`
(`pkgs.id_vagent`). Wrap it with your host's absolute tool paths:

```sh
vagent --systemctl /run/current-system/sw/bin/systemctl --ssh …/bin/ssh run --slot 1 --branch fix-flaky-test
```

## Cargo

```sh
cargo install id_vagent
vagent run --slot 1 --branch fix-flaky-test --repo https://github.com/you/repo.git
```

`--repo` defaults to nixos-dotfiles; `vagent --help` prints the usage.

## Development

[devenv](https://devenv.sh): `devenv shell`, then `check` (fmt, clippy, tests,
packaging) and `check-nix` (the flake's checks). `devenv test` runs both, as CI
does. See [AGENTS.md](AGENTS.md).

## License

MIT
