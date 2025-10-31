{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
        };

        ruby = pkgs.ruby;

      in {
        # Development shell with Ruby, Bundler, Bundix, Node, etc.
        devShell = pkgs.mkShell {
          buildInputs = [
            ruby
            pkgs.bundler
            pkgs.bundix
            pkgs.nodejs_24
          ];

          shellHook = ''
            echo "Ruby version: $(${ruby}/bin/ruby -v)"
            echo "Bundler version: $(bundler -v)"
          '';
        };

        # Build an aarch64 container image using cross compilation
        packages.prodContainer =
          let
            armPkgs = import nixpkgs {
              system = system;
              crossSystem = { config = "aarch64-unknown-linux-gnu"; };
            };

            # Combine Ruby and any extra runtime deps
            runtimeEnv = armPkgs.buildEnv {
              name = "runtime-env";
              paths = [
                (armPkgs.ruby.override { yjitSupport = false; })
                armPkgs.nodejs_24
                armPkgs.bundler
              ];
              ignoreCollisions = true;
            };
          in
          armPkgs.dockerTools.buildImage {
            name = "deephack-on-tech";
            tag = "latest";

            copyToRoot = runtimeEnv;

            architecture = "aarch64-linux";

            config = {
              Cmd = [ "bash" ];
              Env = [];
              WorkingDir = "/workspace";
            };
          };
      });
}
