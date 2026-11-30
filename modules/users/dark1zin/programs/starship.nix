{...}: {
  flake.nixosModules.dark1zin-starship = {
    pkgs,
    config,
    ...
  }: let
    userName = config.preferences.user.name;
    inherit (config.preferences.user) assetsRoot;
  in {
    environment.systemPackages = [pkgs.starship];

    programs.starship.enable = true;

    home-manager.users.${userName} = {config, ...}: let
      hmConfig = config;
    in {
      xdg.configFile."starship.toml".source =
        hmConfig.lib.file.mkOutOfStoreSymlink "${assetsRoot}/starship.toml";
    };
  };
}
