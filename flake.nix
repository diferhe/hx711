{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    rust-overlay.url = "github:oxalica/rust-overlay";
    flake-utils.url = "github:numtide/flake-utils";
  };
  outputs = {
    self,
    nixpkgs,
    nixpkgs-unstable,
    rust-overlay,
    flake-utils,
    ...
  }:
    flake-utils.lib.eachDefaultSystem (
      system: let
        overlays = [
          rust-overlay.overlays.default
        ];
        pkgs = import nixpkgs {
          inherit system overlays;
        };
        pkgs-unstable = import nixpkgs-unstable {
          inherit system overlays;
        };
        rustToolchain = pkgs.rust-bin.selectLatestNightlyWith (
          toolchain:
            toolchain.default.override {
              extensions = [
                "rust-src"
                "miri"
                "rustfmt"
              ];
              targets = ["riscv32imc-unknown-none-elf"];
            }
        );
      in {
        formatter = nixpkgs.legacyPackages.${system}.alejandra;
        devShells.default = pkgs.mkShell {
          buildInputs =
            (with pkgs; [
              rustToolchain
              nixfmt-rfc-style
              rustfmt
              # probe-rs
              flip-link
            ])
            ++ (with pkgs-unstable; [
              rust-analyzer
              espflash
              cargo-espflash
            ]);
        };
      }
    );
}
