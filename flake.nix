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
      packages.${system}.default = pkgs.rustPlatform.buildRustPackage {
        pname = "pomotimer";
        version = "0.1.0";
        src = ./.;

        cargoLock = {
          lockFile = ./Cargo.lock;
        };

        nativeBuildInputs = with pkgs; [
          pkg-config
          makeWrapper
        ];

        buildInputs = with pkgs; [
          openssl
          aws-lc
        ];

        postInstall = ''
          wrapProgram $out/bin/pomotimer \
            --prefix PATH : ${pkgs.lib.makeBinPath [ pkgs.libnotify ]}
        '';
      };

      devShells.${system}.default = pkgs.mkShell {
        # Tool yang dibutuhkan saat proses kompilasi
        nativeBuildInputs = with pkgs; [
          pkg-config
        ];

        # Toolchain Rust & library sistem yang dibutuhkan crate (misal reqwest butuh openssl)
        buildInputs = with pkgs; [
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
