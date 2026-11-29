{den, ...}:{
  den.aspects.hardware.provides.tablet = {
    includes = [
      (den.provides.unfree [
        "wootility"
      ])
    ];

    nixos = {
      hardware.uinput.enable = true;
      hardware.opentabletdriver = {
        enable = true;
        daemon.enable = true;
      };
      hardware.wooting.enable = true;
    };
  };
}
