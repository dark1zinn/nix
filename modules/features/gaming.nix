{...}: {
  flake.nixosModules.gaming = {pkgs, ...}: {
    programs = {
      gamemode.enable = true;
      gamescope.enable = true;
      steam = {
        enable = true;
        extraCompatPackages = with pkgs; [proton-ge-bin];
        extraPackages = with pkgs; [SDL2 apple-cursor];
        protontricks.enable = true;
      };
    };

    environment.systemPackages = with pkgs; [
      dxvk
    ];

    # /dev/ntsync: kernel NT sync primitives used by recent Wine/Proton.
    boot.kernelModules = ["ntsync"];

    services.zerotierone.enable = true;
  };
}
