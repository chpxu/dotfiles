{ inputs, ... }:
{
  imports = [
    (inputs.flake-file.flakeModules.dendritic or { })
    (inputs.den.flakeModules.dendritic or { })
  ];

  # other inputs may be defined at a module using them.
  flake-file.inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    den.url = "github:denful/den/890c5a3405856570ced052811d064b0a06e4ba61";
    flake-file.url = "github:vic/flake-file";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hyprland.url = "github:hyprwm/Hyprland/11cbc6c577b84ffb1edf4df3fc5b6128c3ae6947";
    # hyprland-plugins = {
    #   url = "github:hyprwm/hyprland-plugins";
    #   inputs.hyprland.follows = "hyprland";
    # };
    #nix-gaming.url = "github:fufexan/nix-gaming/";
    #hyprsplit = {
    #  url = "github:shezdy/hyprsplit";
    #  inputs.hyprland.follows = "hyprland"; # <- make sure this line is present for the plugin to work as intended
    #};
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    cachy = {
      url = "github:xddxdd/nix-cachyos-kernel/release";
    };
    materials = {
      url = "github:chpxu/materials-flake";
    };
    nvchad = {
      url = "github:nix-community/nix4nvchad";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nvchad-starter.follows = "nvchad-config";
    };
    #textfox.url = "github:adriankarlen/textfox";
    nordic.url = "github:chpxu/nordic";
    nvchad-config = {
      url = "github:chpxu/nvchad-config";
      # Or for a local folder: url = "path:./nvim-config";
      flake = false;
    };
    conquest-lsp.url = "github:chpxu/conquest-lsp";

  };
}
