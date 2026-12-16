_: {
  flake.nixosModules.envPackages =
    {
      config,
      inputs,
      pkgs,
      lib,
      ...
    }:
    {
      environment.systemPackages =
        let
          system = pkgs.stdenv.hostPlatform.system;
        in
        [
          pkgs.ghostty
          pkgs.kitty
          inputs.zen-browser.packages.${system}.default
          inputs.agenix.packages.${system}.default
          inputs.trigo.packages.${system}.default
          inputs.aphelion.packages.${system}.default
          inputs.llm.packages.${system}.opencode2
          inputs.wallpapers.packages.${system}.default
          (inputs.helium.helium.${system} {
            enableFeatures = [
              "WaylandLinuxDrmSyncObj"
              "VaapiVideoDecoder"
              "Vulkan"
              "VulkanFromANGLE"
              "DefaultANGLEVulkan"
            ];
            commandLineArgs = [
              "--ozone-platform=wayland"
              "--ignore-gpu-blocklist"
              "--enable-gpu-rasterization"
              "--enable-zero-copy"
            ];
          })
          pkgs.noctalia
        ];
    };
}
