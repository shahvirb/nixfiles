{ pkgs, ... }:
{
  imports = [
    ../../home-manager/common.nix
    ../../home-manager/ai-tools.nix
    ../../home-manager/python.nix
  ];

  home.packages = [ pkgs.claude-code ];

  home.stateVersion = "26.05";
}
