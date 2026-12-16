{ inputs, ... }:
{
  flake.nixosConfigurations.kraken = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs; };
    modules = [
      inputs.self.nixosModules.common
      inputs.self.nixosModules.kraken
      inputs.self.nixosModules.krakenHardware
      inputs.self.nixosModules.udev
      inputs.self.nixosModules.greeter
      inputs.self.nixosModules.filePicker
      inputs.self.nixosModules.gpu
      inputs.self.nixosModules.ollama
      inputs.self.nixosModules.prometheus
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
