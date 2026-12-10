{
  description = "Lingkungan pengembangan Rust";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  };

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        # Tool yang dibutuhkan saat proses kompilasi
        nativeBuildInputs = with pkgs; [
          pkg-config
        ];

        # Toolchain Rust & library sistem yang dibutuhkan crate (misal reqwest butuh openssl)
        buildInputs = with pkgs; [
          pkgconf
          rustc
          cargo
          rustfmt
          clippy
          rust-analyzer
          openssl
          libnotify
        ];

        # Membantu rust-analyzer membaca source code standar library Rust
        RUST_SRC_PATH = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";
      };
    };
}
