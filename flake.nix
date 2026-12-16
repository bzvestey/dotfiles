{
  description = "Bryan's NixOS and macOS Configuration";

  inputs = {
    # Standard NixOS unstable branch
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-darwin.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    localpkgs = {
      url = "https://tangled.org/bzvestey.minastas.social/nix-custom-packages/archive/main.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Darwin specific inputs ###############################

    # nix-darwin packages
    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    # Homebrew management via nix-darwin
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    # Homebrew: Declarative tap management
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-darwin,
      llm-agents,
      home-manager,
      agenix,
      localpkgs,
      # Darwin
      nix-darwin,
      nix-homebrew,
      homebrew-core,
      homebrew-cask,
      ...
    }@inputs:
    let
      linuxSystem = "x86_64-linux";
      darwinSystem = "aarch64-darwin";

    in
    {
      # NixOS Configurations (Linux)
      nixosConfigurations.framework16nix = nixpkgs.lib.nixosSystem {
        system = linuxSystem;
        specialArgs = { inherit inputs self; };
        modules = [
          {
            nixpkgs.overlays = [
              localpkgs.overlays.default
              llm-agents.overlays.shared-nixpkgs
            ];
          }
          ./hosts/framework16nix/default.nix

          # Agenix
          agenix.nixosModules.default

          # Import the Home Manager NixOS module
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              extraSpecialArgs = { inherit inputs; };
            };
          }
        ];
      };

      nixosConfigurations.framework13nix = nixpkgs.lib.nixosSystem {
        system = linuxSystem;
        specialArgs = { inherit inputs self; };
        modules = [
          {
            nixpkgs.overlays = [
              localpkgs.overlays.default
              llm-agents.overlays.shared-nixpkgs
            ];
          }
          ./hosts/framework13nix/default.nix
          agenix.nixosModules.default
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              extraSpecialArgs = { inherit inputs; };
            };
          }
        ];
      };

      # nix-darwin Configurations (macOS)
      darwinConfigurations.minastas-ai-mini = nix-darwin.lib.darwinSystem {
        system = darwinSystem;
        specialArgs = { inherit inputs self; };
        modules = [
          {
            nixpkgs.overlays = [
              localpkgs.overlays.default
              llm-agents.overlays.shared-nixpkgs
              nix-darwin.overlays.default
            ];
          }
          ./hosts/darwin-minastas-ai-mini/default.nix
          agenix.darwinModules.default
          home-manager.darwinModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              extraSpecialArgs = { inherit inputs; };
            };
          }
        ];
      };

      checks.${darwinSystem} = {
        darwin-configuration = self.darwinConfigurations.minastas-ai-mini.system;
        work-mac-configuration = self.darwinConfigurations.bryan-work-mac.system;
      };

      darwinConfigurations.bryan-work-mac = nix-darwin.lib.darwinSystem {
        system = darwinSystem;
        specialArgs = { inherit inputs self; };
        modules = [
          {
            nixpkgs.overlays = [
              llm-agents.overlays.shared-nixpkgs
              nix-darwin.overlays.default
            ];
          }
          ./hosts/darwin-bryan-work-mac/default.nix
          agenix.darwinModules.default
          home-manager.darwinModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              extraSpecialArgs = { inherit inputs; };
            };
          }
        ];
      };

      # Expose the darwin configuration for standalone use
      darwinPackages.${darwinSystem} = self.darwinConfigurations.minastas-ai-mini.pkgs;

      # Formatters
      formatter.${linuxSystem} = nixpkgs.legacyPackages.${linuxSystem}.nixfmt;
      formatter.${darwinSystem} = nixpkgs-darwin.legacyPackages.${darwinSystem}.nixfmt;

      # Development Shells
      devShells.${linuxSystem}.default =
        let
          pkgs = import nixpkgs {
            system = linuxSystem;
            config.allowUnfree = true;
          };
        in
        pkgs.mkShell {
          buildInputs = with pkgs; [
            # Nix tools
            nil
            nixfmt
            statix
            deadnix
            agenix.packages.${linuxSystem}.default

            # Development tools
            zellij

            # AI tools
            claude-code
          ];
          shellHook = ''
            echo "Welcome to your Nix development environment!"
            # zellij -l ./development.kdl
          '';
        };

      devShells.${darwinSystem}.default =
        let
          pkgs = import nixpkgs-darwin {
            system = darwinSystem;
            config.allowUnfree = true;
          };
        in
        pkgs.mkShell {
          buildInputs = with pkgs; [
            # Nix tools
            nil
            nixfmt
            statix
            deadnix

            # Development tools
            zellij

            # AI tools
            claude-code
          ];
          shellHook = ''
            echo "Welcome to your macOS Nix development environment!"
            # zellij -l ./development.kdl
          '';
        };
    };
}
