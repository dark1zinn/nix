{...}: {
  flake.nixosModules.dark1zin-vicinae = {config, ...}: {
    home-manager.users.${config.preferences.user.name} = {
      programs.vicinae = {
        enable = true;
        # Start the Vicinae server with the graphical session.
        systemd.enable = true;
        # Keep settings.json writable by Vicinae; declared keys apply as overrides.
        mutableSettings = true;
        settings = {
          theme.name = "catppuccin-mocha";
        };
      };
    };
  };
}
