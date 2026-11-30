{...}: {
  flake.nixosModules.dark1zin-kitty = {
    lib,
    config,
    ...
  }: let
    userName = config.preferences.user.name;
    inherit (config.preferences.user) assetsRoot;
  in {
    home-manager.users.${userName} = {config, ...}: let
      hmConfig = config;
    in {
      programs.kitty.enable = true;

      xdg.configFile."kitty/kitty.conf".source = lib.mkForce (
        hmConfig.lib.file.mkOutOfStoreSymlink "${assetsRoot}/kitty/kitty.conf"
      );

      xdg.configFile."xdg-terminals.list".source =
        hmConfig.lib.file.mkOutOfStoreSymlink "${assetsRoot}/kitty/xdg-terminals.list";
    };
  };
}
