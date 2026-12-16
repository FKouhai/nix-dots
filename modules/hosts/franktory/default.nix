{ inputs, ... }:
{
  flake.nixosConfigurations.franktory = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs; };
    modules = [
      inputs.self.nixosModules.common
      inputs.self.nixosModules.franktory
      inputs.self.nixosModules.franktoryHardware
      inputs.self.nixosModules.udev
      inputs.self.nixosModules.greeter
      inputs.self.nixosModules.filePicker
      inputs.self.nixosModules.hostOptions
      inputs.self.nixosModules.envPackages
      inputs.self.nixosModules.nixConfig
      inputs.self.nixosModules.fishConfig
      inputs.home-manager.nixosModules.home-manager
      {
        home-manager = {
          useUserPackages = true;
          useGlobalPkgs = true;
          sharedModules = [ inputs.agenix.homeManagerModules.age ];
          users.franky = import "${inputs.self}/modules/home.nix";
          extraSpecialArgs = {
            inherit inputs;
            system = "x86_64-linux";
          };
        };
      }
    ];
  };
}
