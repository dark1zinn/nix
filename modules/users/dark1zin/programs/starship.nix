{...}: {
  flake.nixosModules.dark1zin-starship = {config, ...}: let
    userName = config.preferences.user.name;
    inherit (config.preferences.user) assetsRoot;
  in {
    programs.starship.enable = true;

    home-manager.users.${userName} = {config, ...}: let
      hmConfig = config;
    in {
      xdg.configFile."starship.toml".source =
        hmConfig.lib.file.mkOutOfStoreSymlink "${assetsRoot}/starship.toml";
    };
  };
}
