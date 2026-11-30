{...}: {
  flake.nixosModules.dark1zin-dux-shell = {config, ...}: {
    programs.dux-shell = {
      enable = true;
      systemd = {
        enable = true;
        restartIfChanged = true;
      };
    };

    services.displayManager.dux-greeter = {
      enable = true;
      compositor.name = "niri";
      configHome = "/home/${config.preferences.user.name}";
      configFiles = [
        "/home/${config.preferences.user.name}/.config/DankMaterialShell/settings.json"
      ];
    };
  };
}
