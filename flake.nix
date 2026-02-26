{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nix-wasm = {
      url = "github:ners/nix-wasm";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    miso = {
      url = "github:haskell-miso/miso";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs:
    with builtins;
    let
      inherit (inputs.miso.inputs) nixpkgs;
      inherit (nixpkgs) lib;
      sourceFilter = root: with lib.fileset; toSource {
        inherit root;
        fileset = fileFilter
          (file: any file.hasExt [ "cabal" "hs" "md" "LICENSE" ])
          root;
      };
      haskell-overlay = pkgs: hfinal: hprev: with pkgs.haskell.lib.compose; {
        miso = enableCabalFlag "template-haskell" (hfinal.callCabal2nix "miso" inputs.miso { });
        ${pname} = hfinal.callCabal2nix pname (sourceFilter ./.) { };
      };
      pname = "miso-graphql";
    in
    inputs.miso.inputs.flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system}.extend (final: prev: {
          haskell = prev.haskell // {
            packageOverrides = lib.composeManyExtensions [
              prev.haskell.packageOverrides
              (haskell-overlay prev)
            ];
          };
        });
        wasmPkgs = inputs.nix-wasm.legacyPackages.${system}.haskell.packages.ghc912.extend (haskell-overlay pkgs);
      in
      {
        packages = {
          nixosConfigurations.vm = import ./vm { inherit lib system; };
          default = wasmPkgs.${pname};
        };

        devShells = {
          default = pkgs.haskell.packages.ghc9122.shellFor {
            packages = ps: [ ps.${pname} ];
            nativeBuildInputs = [
              pkgs.haskellPackages.cabal-install
              pkgs.haskellPackages.fourmolu
              pkgs.haskell.packages.ghc9122.haskell-language-server
              pkgs.nixos-shell
            ];
          };
          wasm = wasmPkgs.shellFor {
            packages = ps: [ ps.${pname} ];
            nativeBuildInputs = [
              inputs.nix-wasm.legacyPackages.${system}.cabal-install
            ];
          };
          devShells.ghcjs = inputs.miso.outputs.devShells.${system}.ghcjs;
        };
      }
    );
}
