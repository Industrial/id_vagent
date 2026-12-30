{
  description = "id_vagent: one microVM per agent session: start a slot, attach over vsock, export the branch, tear down";

  # Consumers set `inputs.nixpkgs.follows`, so this pin only matters for
  # building the repository on its own. The flake takes nothing from devenv:
  # devenv.nix is the development environment, this file is what consumers get.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  # The coverage gate's tool, for devenv.nix's `coverage` script, which reads
  # this input's pin from flake.lock. It is here, tag-pinned, so equilibrium
  # moves it like any other id_v* pin; the outputs below never use it.
  inputs.id_vcov = {
    url = "github:Industrial/id_vcov/v0.1.1";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = {
    self,
    nixpkgs,
    ...
  }: let
    # systemd units, vsock and microvm.nix guests: Linux only.
    systems = ["x86_64-linux" "aarch64-linux"];
    forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
  in {
    packages = forAllSystems (pkgs: rec {
      id_vagent = pkgs.callPackage ./nix/package.nix {};
      default = id_vagent;
    });

    overlays.default = final: _prev: {
      id_vagent = final.callPackage ./nix/package.nix {};
    };

    # No nixosModules yet: the slots (one microvm.nix guest per slot, its egress
    # proxy, its sandboxed VMM) are declared by the consumer, e.g. nixos-dotfiles'
    # features/ai/agent-vm, which wraps this package with the host's absolute
    # tool paths (--systemctl, --ssh, --ssh-keygen, --ssh-proxy, --git, --cp).

    checks = forAllSystems (pkgs: {
      # The package builds with its tests on (nix/package.nix: doCheck).
      package = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
    });

    formatter = forAllSystems (pkgs: pkgs.alejandra);
  };
}
