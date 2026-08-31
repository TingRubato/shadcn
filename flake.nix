{
  description = "shadcn development environment";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/25.11-pre";
    flake-utils.url = "github:numtide/flake-utils";
    devshell.url = "github:numtide/devshell";
  };

  outputs = { self, nixpkgs, flake-utils, devshell }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [ devshell.overlays.default ];
        };
      in
      {
        devShells.default = pkgs.devshell.mkShell {
          name = "shadcn-dev";

          packages = with pkgs; [
            # Node.js and npm
            nodejs_22
            nodePackages.pnpm
            nodePackages.npm

            # Development tools
            git
            curl
            jq

            # Optional: TypeScript support
            nodePackages.typescript
            nodePackages.typescript-language-server
          ];

          env = [
            {
              name = "NODE_ENV";
              value = "development";
            }
            {
              name = "PNPM_HOME";
              value = "$HOME/.local/share/pnpm";
            }
          ];

          commands = [
            {
              name = "dev";
              help = "Start the development server";
              command = "pnpm dev";
            }
            {
              name = "build";
              help = "Build the project";
              command = "pnpm build";
            }
            {
              name = "lint";
              help = "Run the linter";
              command = "pnpm lint";
            }
            {
              name = "type-check";
              help = "Run TypeScript type checking";
              command = "pnpm type-check";
            }
          ];
        };
      });
}
