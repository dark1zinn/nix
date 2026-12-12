{...}: {
  flake.nixosModules.dark1zin-kitty = {config, ...}: let
    inherit (config.preferences.user) assetsRoot;
  in {
    home-manager.users.${config.preferences.user.name} = {
      config,
      pkgs,
      ...
    }: let
      link = config.lib.file.mkOutOfStoreSymlink;
    in {
      # kitty.conf is tracked in assets/kitty; Home Manager's programs.kitty
      # would generate one inside the linked folder, so only the package is
      # installed here.
      home.packages = [pkgs.kitty];

      xdg.configFile."kitty".source = link "${assetsRoot}/kitty";
      # Top-level file in ~/.config, so it stays a file link.
      xdg.configFile."xdg-terminals.list".source = link "${assetsRoot}/xdg-terminals.list";
    };
  };
}
