{...}: {
  flake.nixosModules.power = _: {
    services.power-profiles-daemon.enable = true;

    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="usb", ATTR{bInterfaceClass}=="03", ATTR{power/autosuspend}="-1"
      ACTION=="add", SUBSYSTEM=="usb", TEST=="power/control", ATTR{../interface}=="*[Mm]ouse*", ATTR{power/control}="on"
      ACTION=="add", SUBSYSTEM=="usb", TEST=="power/control", ATTR{../interface}=="*[Kk]eyboard*", ATTR{power/control}="on"
      ACTION=="add", SUBSYSTEM=="usb", TEST=="power/control", ATTR{../product}=="*[Mm]ouse*", ATTR{power/control}="on"
      ACTION=="add", SUBSYSTEM=="usb", TEST=="power/control", ATTR{../product}=="*[Kk]eyboard*", ATTR{power/control}="on"
    '';
  };
}
