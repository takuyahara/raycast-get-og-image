{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    { nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          name = "get-og-image";
          packages = with pkgs; [
            gitflow
            bash-completion
            nodejs_24
            pinact
          ];
          shellHook =
          ''
            . "${pkgs.bash-completion}/etc/profile.d/bash_completion.sh"
          '';
        };
      }
    );
}