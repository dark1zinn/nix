{...}: {
  flake.nixosModules.dark1zin-helix = {
    pkgs,
    config,
    ...
  }: let
    userName = config.preferences.user.name;
    inherit (config.preferences.user) assetsRoot;
  in {
    environment.systemPackages = [pkgs.helix];

    home-manager.users.${userName} = {config, ...}: let
      hmConfig = config;
    in {
      programs.helix = {
        enable = true;
        defaultEditor = true;
      };

      xdg.configFile."helix" = {
        source = hmConfig.lib.file.mkOutOfStoreSymlink "${assetsRoot}/helix";
        force = true;
        recursive = true;
      };
    };
  };
}
