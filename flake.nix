{
  description = "persona-pi — Nix-packaged Pi harness for Persona";

  inputs = {
    nixpkgs.url = "github:LiGoldragon/nixpkgs?ref=main";
    pi-src = {
      url = "github:earendil-works/pi?ref=v0.75.3";
      flake = false;
    };
  };

  outputs =
    inputs:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = function:
        builtins.listToAttrs (
          map (system: {
            name = system;
            value = function system;
          }) systems
        );
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = import inputs.nixpkgs { inherit system; };
        in
        rec {
          pi-subagents = pkgs.callPackage ./nix/pi-subagents.nix { };
          pi-linkup = pkgs.callPackage ./nix/pi-linkup.nix { };
          persona-pi-criomos = pkgs.callPackage ./nix/persona-pi-criomos.nix { };
          persona-pi = pkgs.callPackage ./nix/persona-pi.nix {
            inherit inputs;
            inherit pi-subagents pi-linkup persona-pi-criomos;
          };
          pi = persona-pi;
          default = persona-pi;
        }
      );

      checks = forAllSystems (
        system:
        let
          pkgs = import inputs.nixpkgs { inherit system; };
          packages = inputs.self.packages.${system};
        in
        {
          persona-pi-package-layout = pkgs.callPackage ./checks/persona-pi-package-layout.nix {
            persona-pi = packages.persona-pi;
          };
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = import inputs.nixpkgs { inherit system; };
          packages = inputs.self.packages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = [
              packages.persona-pi
              pkgs.jq
              pkgs.nixfmt-rfc-style
            ];

            shellHook = ''
              echo "persona-pi devshell: packaged pi is first on PATH."
              echo "Run: pi list"
              echo "Run: pi --mode rpc --no-session"
            '';
          };
        }
      );
    };
}
