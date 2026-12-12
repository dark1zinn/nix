{...}: {
  flake.nixosModules.dark1zin-vicinae = {config, ...}: let
    inherit (config.preferences.user) assetsRoot;
  in {
    home-manager.users.${config.preferences.user.name} = {config, ...}: {
      programs.vicinae = {
        enable = true;
        # Start the Vicinae server with the graphical session.
        systemd.enable = true;
      };

      # Settings (themes included) live in the tracked settings.json, which
      # Vicinae rewrites from its UI; a folder link keeps those saves.
      xdg.configFile."vicinae".source =
        config.lib.file.mkOutOfStoreSymlink "${assetsRoot}/vicinae";
    };
  };
}
