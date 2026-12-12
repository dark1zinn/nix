{...}: {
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
      # nh picks the flake from programs.nh.flake and the host from the hostname.
      buildnix = "nh os switch";
      lg = "lazygit";
    };

    services.tailscale.enable = true;

    home-manager.users.${userName} = {config, ...}: let
      hmConfig = config;
    in {
      home.username = userName;
      home.homeDirectory = "/home/${userName}";
      # Independent of system.stateVersion. 25.05 vs 25.11 only differs for
      # Darwin modules, so it is left as is rather than changed back.
      home.stateVersion = "25.11";

      xdg.configFile =
        {
          "nixpkgs/config.nix".source =
            hmConfig.lib.file.mkOutOfStoreSymlink "${assetsRoot}/nixpkgs/config.nix";
          "tmux/tmux.conf".source =
            hmConfig.lib.file.mkOutOfStoreSymlink "${assetsRoot}/tmux/tmux.conf";
        }
        # App configs tracked in assets, linked as whole folders so apps that
        # save by replacing files still write into the repo.
        // lib.genAttrs ["gh" "Proton"] (name: {
          source = hmConfig.lib.file.mkOutOfStoreSymlink "${assetsRoot}/${name}";
        });

      home.packages = with pkgs; [
        obsidian
        yazi
        gh
        proton-vpn
        trayscale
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
    };
  };
}
