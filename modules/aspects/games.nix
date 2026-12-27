{ den, ... }:
{
  den.aspects.gaming = {
    includes = [
      (den.provides.unfree [
        "steam"
        "steam-unwrapped"
        "osu-lazer-bin"
        "vintagestory"
        "epic-games-launcher"
      ])
    ];
    nixos =
      {
        pkgs,
        lib,
        ...
      }:
      {

        programs.steam = {
          enable = lib.mkDefault false;
          remotePlay.openFirewall = lib.mkDefault false; # Open ports in the firewall for Steam Remote Play
          dedicatedServer.openFirewall = lib.mkDefault false;
          extraCompatPackages = with pkgs; [
            proton-ge-bin
          ];
        };
        programs.gamemode = {
          enable = true;
          enableRenice = true;
        };
        programs.gamescope = {
          enable = true;
          args = [ "--force-grab-cursor" ];
        };
      };
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          heroic
          epic-games-launcher
        ];
      };
    provides.minecraft = {
      homeManager =
        { pkgs, ... }:
        {
          home.packages = [
            pkgs.prismlauncher
            pkgs.vintagestory
          ];
        };
    };
    provides.osu = {
      homeManager =
        { pkgs, ... }:
        {
          home.packages = [

            pkgs.osu-lazer-bin
          ];
        };
    };
  };
}
