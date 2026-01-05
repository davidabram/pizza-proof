{
  description = "Ambiente di sviluppo Lean per dimostrazioni sulla pizza";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            lean4
          ];

          shellHook = ''
            echo "🍕 Ambiente di sviluppo Lean caricato! 🤌"
            echo "Versione Lean: $(lean --version)"
            echo "Versione Lake: $(lake --version)"

            # Inizializza il progetto Lake se necessario
            if [ ! -d ".lake" ]; then
              echo "🍕 Inizializzazione progetto Lake..."
              lake update
            fi
          '';
        };
      }
    );
}
