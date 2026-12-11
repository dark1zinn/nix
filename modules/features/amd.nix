{...}: {
  flake.nixosModules.amd = {
    pkgs,
    lib,
    config,
    ...
  }: {
    hardware.amdgpu.initrd.enable = true;
    hardware.amdgpu.overdrive.enable = true;

    services.xserver.videoDrivers = ["amdgpu"];
    boot.initrd.kernelModules = ["amdgpu"];

    services.lact.enable = true;

    # Switch the LACT GPU profile with the power-profiles-daemon profile.
    systemd.services.lact-monitor = lib.mkIf config.services.power-profiles-daemon.enable {
      description = "Monitor PowerProfiles and update LACT profile";
      after = ["lactd.service" "power-profiles-daemon.service"];
      wants = ["lactd.service" "power-profiles-daemon.service"];
      serviceConfig = {
        Type = "simple";
        ExecStartPre = lib.getExe (pkgs.writeShellApplication {
          name = "lact-initial-set";
          runtimeInputs = [pkgs.lact pkgs.glib pkgs.dbus pkgs.power-profiles-daemon];
          text = ''
            profile=$(powerprofilesctl get)
            if [[ $profile == "power-saver" ]]; then
                lact cli profile set "power-saver"
            else
                lact cli profile set "default"
            fi
          '';
        });
        ExecStart = lib.getExe (pkgs.writeShellApplication {
          name = "lact-watcher";
          runtimeInputs = [pkgs.libnotify pkgs.lact pkgs.glib pkgs.dbus];
          text = ''
            gdbus monitor --system --dest net.hadess.PowerProfiles |
            while read -r line; do
                if [[ $line =~ ActiveProfile ]]; then
                    profile=$(echo "$line" | grep -oP "(?<=<').+?(?='>)")

                    if [[ $profile == "power-saver" ]]; then
                        lact cli profile set "power-saver"
                    else
                        lact cli profile set "default"
                    fi
                fi
            done
          '';
        });
        Restart = "always";
        # Back off instead of spinning if gdbus or lact keeps failing.
        RestartSec = 5;
        User = "root";
      };
      wantedBy = ["multi-user.target"];
    };
  };
}
