{inputs, ...}: {
  flake.nixosModules.dark1zin-home = {
    pkgs,
    lib,
    config,
    ...
  }: let
    userName = config.preferences.user.name;
    inherit (config.preferences.user) assetsRoot;
    # Single source of truth for the cursor (keep assets/Xresources in sync).
    cursor = {
      name = "macOS";
      package = pkgs.apple-cursor;
      size = 26;
    };
  in {
    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    home-manager.backupFileExtension = "hm-bak";

    environment.variables = {
      EDITOR = "hx";
      VISUAL = "hx";
      XKB_DEFAULT_LAYOUT = "br";
      TERMINAL = "kitty";
    };

    # Set through PAM so the greetd/niri session sees them, not only shells.
    environment.sessionVariables = {
      XCURSOR_THEME = cursor.name;
      XCURSOR_SIZE = toString cursor.size;
      XCURSOR_SUPPRESS_RANDR_SIZE = "1";
    };

    programs.bash.shellAliases = {
      # This 'buidlnix' is a poor alias since it constraints its exectution for a specific folder and host
      # Must be improved later
      buildnix = "sudo nixos-rebuild switch --flake ~/nixos#midas";
      lg = "lazygit";
    };

    home-manager.users.${userName} = {config, ...}: let
      hmConfig = config;
    in {
      home.username = userName;
      home.homeDirectory = "/home/${userName}";
      home.stateVersion = "25.11";

      home.activation.backupExistingConfigs = inputs.home-manager.lib.hm.dag.entryBefore ["writeBoundary"] ''
        backup_dir="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
        files_to_backup=(
          "$HOME/.Xresources"
          "$HOME/.local/share/icons/default/index.theme"
          "$HOME/.config/gtk-4.0/settings.ini"
          "$HOME/.config/gtk-4.0/gtk.css"
          "$HOME/.config/gtk-4.0/colors.css"
          "$HOME/.config/gtk-4.0/dank-colors.css"
          "$HOME/.config/gtk-4.0/window_decorations.css"
          "$HOME/.config/gtk-3.0/settings.ini"
          "$HOME/.config/gtk-3.0/gtk.css"
          "$HOME/.config/gtk-3.0/colors.css"
          "$HOME/.config/gtk-3.0/dank-colors.css"
          "$HOME/.config/gtk-3.0/window_decorations.css"
          "$HOME/.gtkrc-2.0"
        )

        for file in "''${files_to_backup[@]}"; do
          if [[ -f "$file" && ! -L "$file" ]]; then
            $DRY_RUN_CMD mkdir -p "$backup_dir/$(dirname "''${file#$HOME/}")"
            $DRY_RUN_CMD mv -v "$file" "$backup_dir/''${file#$HOME/}"
            echo "Backed up $file to $backup_dir"
          fi
        done
      '';

      xdg.configFile."nixpkgs/config.nix".source =
        hmConfig.lib.file.mkOutOfStoreSymlink "${assetsRoot}/nixpkgs/config.nix";
      
      xdg.configFile."tmux/tmux.conf".source =
        hmConfig.lib.file.mkOutOfStoreSymlink "${assetsRoot}/tmux/tmux.conf";

      home.packages = with pkgs; [
        obsidian
        yazi
        gh
        proton-vpn
        tmux
        # kew
        # nnn
        lazydocker
        lazygit
        fastfetch
        labymod-launcher
        parsec-bin
        kdePackages.dolphin # Must replace for a better one later
      ];

      home.pointerCursor = {
        enable = true;
        inherit (cursor) name package size;
        dotIcons.enable = true;
        gtk.enable = true;
        hyprcursor.enable = true;
        sway.enable = true;
        x11.enable = true;
      };

      # The cursor module otherwise generates a competing store-backed file.
      xresources.properties = lib.mkForce null;

      home.file.".Xresources" = {
        source = hmConfig.lib.file.mkOutOfStoreSymlink "${assetsRoot}/Xresources";
        onChange = ''
          if [[ -v DISPLAY ]]; then
            ${lib.getExe pkgs.xrdb} -merge "$HOME/.Xresources"
          fi
        '';
      };

      xsession.profileExtra =
        ''${lib.getExe pkgs.xrdb} -merge "$HOME/.Xresources"'';
    };
  };
}
