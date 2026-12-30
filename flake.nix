{
  description = "aferreira nixos config";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.05";
    
    # Nixpkgs Unstable
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    # Home manager
    home-manager.url = "github:nix-community/home-manager/release-25.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Nixos-hardware
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    # Nix-colors
    nix-colors.url = "github:misterio77/nix-colors";

    # Secrets management
    sops-nix.url = "github:mic92/sops-nix";

    # Nixified Spicetify
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Devenv
    devenv.url = "github:cachix/devenv/latest";

    # Hyprland
    hyprland.url = "github:hyprwm/Hyprland";

    # eww-hyprland
    eww = {
      url = "github:elkowar/eww";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  
    # Story reader (nixosModules.default → services.subamiso-reader). A local
    # checkout: after changing nix/module.nix there, run
    #   nix flake lock --update-input subamiso-reader
    subamiso-reader = {
      url = "git+file:///home/aferreira/projects/story/reader";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    # vscode-server
    vscode-server = {
      url = "github:nix-community/nixos-vscode-server";
    };

    # plasma-manager
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    # Niri
    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
      inputs.quickshell.follows = "quickshell";
    };

    quickshell = {
      url = "github:outfoxxed/quickshell";
      inputs.nixpkgs.follows = "nixpkgs-unstable";

    };

    # Claude Desktop (unofficial Linux repackage)
    claude-desktop = {
      url = "github:aaddrick/claude-desktop-debian";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

  };

  outputs = { self, nixpkgs, nixpkgs-unstable, home-manager, devenv, sops-nix, plasma-manager, noctalia, quickshell, ... }@inputs:
    let
      inherit (self) outputs;
      forEachSystem = nixpkgs.lib.genAttrs [ "x86_64-linux" ];
      forEachPkgs = f: forEachSystem (sys: f nixpkgs.legacyPackages.${sys});
      
      # Overlay to provide unstable packages
      unstableOverlay = final: prev: {
        unstable = nixpkgs-unstable.legacyPackages.${prev.system};
      };
    in
    {
      nixosModules = import ./modules/nixos;
      homeManagerModules = import ./modules/home-manager;
      
      overlays = {
        unstable-packages = unstableOverlay;
      } // import ./overlays { inherit inputs outputs; };

      packages = forEachPkgs (pkgs: import ./pkgs { inherit pkgs; });
      devShells = forEachPkgs (pkgs: import ./shell.nix { inherit pkgs; });

      nixosConfigurations = {
        # Work Laptop
        kiryu = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs outputs; };
          modules = [./hosts/kiryu ];
        };

        # Main Desktop
        mugendramon = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs outputs; };
          modules = [./hosts/mugendramon ];
        };

        # Home Server
        gigadramon = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs outputs; };
          modules = [
            ./hosts/gigadramon 
            inputs.vscode-server.nixosModules.default
          ];
        };
      };

      homeConfigurations = {
        # Work Laptop
        "aferreira@kiryu" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = { inherit inputs outputs; };
          modules = [ ./home/kiryu.nix ];
        };

        # Main Desktop
        "aferreira@mugendramon" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = { inherit inputs outputs; };
          modules = [ ./home/mugendramon.nix ];
        };

        # Home Server
        "aferreira@gigadramon" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = { inherit inputs outputs; };
          modules = [ ./home/gigadramon.nix ];
        };
      };
    };
}
