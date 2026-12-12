{
  flake.nixosModules.dark1zin-niri = {
    pkgs,
    config,
    ...
  }: let
    inherit (config.preferences.user) assetsRoot;
  in {
    programs.niri.enable = true;

    environment.systemPackages = with pkgs; [
      swayidle
    ];

    # Whole folder: DMS rewrites files here (dms/*.kdl, config.kdl backups),
    # so its saves land in the repo instead of replacing per-file links.
    home-manager.users.${config.preferences.user.name} = {config, ...}: {
      xdg.configFile."niri".source =
        config.lib.file.mkOutOfStoreSymlink "${assetsRoot}/niri";
    };
  };
}
