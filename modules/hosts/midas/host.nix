{
  inputs,
  self,
  ...
}: {
  flake.nixosModules.midas = {
    pkgs,
    config,
    ...
  }: {
    imports = [
      self.nixosModules.base

      # Features — comment/uncomment to plug/unplug
      self.nixosModules.audio
      self.nixosModules.bluetooth
      self.nixosModules.graphics
      self.nixosModules.wayland
      self.nixosModules.amd
      self.nixosModules.power
      self.nixosModules.portals
      self.nixosModules.gaming
    ];

    environment.systemPackages = with pkgs; [
      btop
      libsecret # For secret management in keyring
      docker-compose # Compose provider for `docker compose` / `podman compose`
    ];

    programs.corectrl.enable = true;
    services.accounts-daemon.enable = true;

    boot = {
      loader.grub.enable = false;
      loader.systemd-boot.enable = true;
      loader.efi.canTouchEfiVariables = true;
      loader.systemd-boot.configurationLimit = 5;
      initrd.systemd.dbus.enable = true;
      supportedFilesystems.ntfs = true;
      plymouth.enable = true;

      # Latest stable series; follows new majors on flake updates so it never sits on an EOL branch.
      kernelPackages = pkgs.linuxPackages_latest;
      kernelParams = ["quiet"];
      kernelModules = ["k10temp" "cpuid"];
      binfmt.emulatedSystems = ["aarch64-linux"];
    };

    networking = {
      hostName = "midas";
      networkmanager.enable = true;
      firewall = {
        enable = true;
        # Keep "loose": strict filtering drops ProtonVPN/WireGuard return traffic.
        checkReversePath = "loose";
      };
    };

    virtualisation = {
      libvirtd.enable = true;
      # Rootless container engine; `docker` is an alias to podman and each
      # user gets a Docker-API socket at $XDG_RUNTIME_DIR/podman/podman.sock.
      podman = {
        enable = true;
        dockerCompat = true;
      };
      # docker-compose is the intended provider; skip podman's per-call notice.
      containers.containersConf.settings.engine.compose_warning_logs = false;
    };

    # Docker-API clients (lazydocker, docker-compose, testcontainers) talk to
    # the per-user podman socket.
    environment.extraInit = ''
      export DOCKER_HOST="unix://''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/podman/podman.sock"
    '';

    # Manage system VMs without root or polkit prompts.
    users.users.${config.preferences.user.name}.extraGroups = ["libvirtd"];

    hardware = {
      # Realtek RTL8822CE Wi-Fi/Bluetooth and AMD microcode/GPU firmware.
      enableRedistributableFirmware = true;
      graphics.extraPackages = with pkgs; [mesa vulkan-tools];
    };

    services = {
      # Touchpad/input quirks; no longer implied by the X server.
      libinput.enable = true;
      flatpak.enable = true;
      udisks2.enable = true;
      resolved = {
        enable = true;
        # Do not answer LLMNR on untrusted networks.
        settings.Resolve.LLMNR = false;
      };

      # Lenovo conservation mode: stop charging around 60% to preserve the
      # battery. charge_types comes from ideapad_acpi, which may bind after
      # BAT0 appears, so apply it on whichever event comes last.
      udev.extraRules = ''
        ACTION=="add", SUBSYSTEM=="power_supply", KERNEL=="BAT0", TEST=="charge_types", ATTR{charge_types}="Long_Life"
        ACTION=="bind", SUBSYSTEM=="platform", DRIVER=="ideapad_acpi", RUN+="${pkgs.runtimeShell} -c 'echo Long_Life > /sys/class/power_supply/BAT0/charge_types || true'"
      '';

      # Weekly TRIM for the NVMe and SATA SSDs (NixOS default, kept explicit).
      fstrim.enable = true;

      # SMART monitoring of all disks: short self-test daily at 02:00, long
      # self-test on Sundays at 03:00. Warnings go to the journal and wall.
      smartd = {
        enable = true;
        defaults.autodetected = "-a -o on -s (S/../.././02|L/../../7/03)";
        notifications.wall.enable = true;
      };
    };

    # Compressed swap in RAM, preferred over the NVMe swap partition
    # (default priority 5 > -2), which remains as a fallback.
    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = 50;
    };

    # sched_ext: run the latency/power-aware scx_lavd BPF scheduler
    # (switch at runtime with `scxctl`; the kernel falls back to EEVDF on errors).
    services.scx-loader = {
      enable = true;
      config.default_sched = "scx_lavd";
    };

    security = {
      sudo.wheelNeedsPassword = true;
    };

    programs = {
      appimage.enable = true;
      appimage.binfmt = true;
      obs-studio = {
        enable = true;
        # Installs and loads v4l2loopback for the OBS virtual camera.
        enableVirtualCamera = true;
      };
      virt-manager.enable = true;
    };

    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
    nix.settings.auto-optimise-store = true;

    # Release this host was installed with (Nov 2025). Not an upgrade knob: it
    # pins stateful defaults. Moving to 25.11 currently changes nothing here
    # (only gates PostgreSQL, Odoo, Nebula, Transmission, Nextcloud).
    system.stateVersion = "25.05";
  };
}
