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
}
