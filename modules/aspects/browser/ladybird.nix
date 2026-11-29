{
  den.aspects.browsers.provides.ladybird = {
    nixos = {
      #programs.ladybird.enable = true;
    };
    homeManager = {pkgs, ...}:{
      home.packages = [pkgs.ladybird];
    };
 };
}
