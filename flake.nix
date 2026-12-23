{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pi-harness = {
      url = "github:earendil-works/pi/stable";
    };
  };

  outputs =
    {
      nixpkgs,
      nixos-hardware,
      home-manager,
      ...
    }@inputs:
    let
      mkHost = hostModule: nixpkgs.lib.nixosSystem {
        specialArgs = { inherit nixos-hardware; };
        modules = [
          ./configuration.nix
          hostModule
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.markos = import ./users/markos.nix;
            home-manager.extraSpecialArgs = { inherit inputs; };
          }
        ];
      };
    in
    {
      nixosConfigurations = {
        nixos = mkHost ./hosts/nixos;
        t2-nixbook = mkHost ./hosts/nixos/apple-t2.nix;
      };
    };
}
