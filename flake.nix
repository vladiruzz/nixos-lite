{
  description = "Lightweight NixOS laptop";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  inputs.disko = {
    url = "github:nix-community/disko";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  outputs = { self, nixpkgs, disko }: {
    nixosConfigurations.lite = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [ disko.nixosModules.disko ./disko.nix ./configuration.nix ];
    };
  };
}
