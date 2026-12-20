{ lib, pkgs, modulesPath, systemSettings, userSettings, ... }:
{
  nixpkgs.config.allowUnfree = true;

  imports = [
    (modulesPath + "/virtualisation/proxmox-lxc.nix")
    ../../modules/common.nix
    ../../modules/1password.nix
    ../../modules/sshkeys.nix
    ../../modules/doco-cd.nix
    ../../modules/compose-monorepo-sync.nix
    ( import ../../modules/docker.nix {storageDriver = null; inherit pkgs userSettings lib;} )
  ];

  proxmoxLXC = {
    privileged = false;
    manageNetwork = false;
    manageHostName = false;
  };

  networking.firewall = lib.mkMerge [
    { # caddy
      allowedTCPPorts = [ 80 443 ];
      allowedUDPPorts = [ 443 ];
    }
    { # homepage
      allowedTCPPorts = [ 8992 ];
    }
    { # tandoor
      allowedTCPPorts = [ 8014 ];
    }
    { # unifi controller
      allowedTCPPorts = [ 6789 8087 8443 8843 8880 ];
      allowedUDPPorts = [ 1900 3478 5514 10001 ];
    }
    { # netalertx
      allowedTCPPorts = [ 20211 ];
    }
    { # openwebui + litellm
      allowedTCPPorts = [ 3001 4000 ];
    }
    { # codenomad
      allowedTCPPorts = [ 9898 ];
    }
  ];

  homelab.compose-monorepo-sync.enable = true;
  system.stateVersion = "23.11";
}
