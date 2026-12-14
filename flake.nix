{
  description = "Lightweight NixOS laptop";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  inputs.disko = {
    url = "github:nix-community/disko";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  inputs.rice = {
    url = "github:okyashgajjar/Low-Spec-Niri-Dotfiles/bb4ebdb06ce3531c165a2e4471a4d67145a807cf";
    flake = false;
  };
  outputs = { self, nixpkgs, disko, rice }: {
    nixosConfigurations.lite = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit rice; };
      modules = [ disko.nixosModules.disko ./disko.nix ./configuration.nix ];
    };
  };
}
