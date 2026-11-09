{ config, pkgs, lib, ... }:

{
  imports = [
    ../modules/common.nix
  ];

  home.username = "rc";
  home.homeDirectory = "/home/rc";

  home.packages = with pkgs; [
    # ghostty - will bring this back
  ];

  # Disable macOS specific Spotlight activation script on Linux
  home.activation.rsync-home-manager-applications = lib.mkForce "";

  programs.zsh.shellAliases = {
    hms = "home-manager switch --flake '~/projects/dotfiles/home-manager#cr@desktop'";
  };
}
