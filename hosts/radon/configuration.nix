{ lib, pkgs, userSettings, ... }:
{
  nixpkgs.config.allowUnfree = true;

  imports = [
    ./hardware-configuration.nix
    ../../modules/doco-cd.nix
    ../../modules/common.nix
    ../../modules/proxmox-vm.nix
    ../../modules/1password.nix
    ../../modules/sshkeys.nix
    (import ../../modules/docker.nix {
      storageDriver = null;
      inherit pkgs userSettings lib;
    })
  ];

  # Keep the gh token file until the GitHub App has soaked (docs/roadmap.md).
  homelab.doco-cd.legacyGithubToken = true;

  networking.firewall = lib.mkMerge [
    { # hermes: Hindsight memory web UI (no auth, LAN only)
      allowedTCPPorts = [ 19696 ];
    }
  ];

  system.stateVersion = "26.05";
}
