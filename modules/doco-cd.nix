# Host files for a doco-cd manager (see compose-monorepo docs/doco-cd-bringup.md).
# Secret contents are installed by hand from 1Password; this only declares the
# directories and enforces mode and owner. A `z` rule on a missing file is a
# no-op, so a host can import this before its secrets are placed.
{ config, lib, userSettings, ... }:
let
  cfg = config.homelab.doco-cd;
in
{
  options.homelab.doco-cd = {
    dataDir = lib.mkOption {
      type = lib.types.str;
      default = "/home/${userSettings.username}/docker-data/doco-cd";
      description = "Managed checkout storage (DOCO_CD_DATA_DIR).";
    };
    legacyGithubToken = lib.mkEnableOption
      "/etc/doco-cd/github-access-token (gh OAuth token), kept until the GitHub App has soaked";
  };

  config.systemd.tmpfiles.rules = [
    "d /etc/doco-cd 0700 root root - -"
    "z /etc/doco-cd/1password-credentials.json 0600 999 999 - -"
    "z /etc/doco-cd/doco-cd-connect-token 0600 root root - -"
    # GitHub App `shahvirb-doco-cd`, one key shared by all hosts.
    "z /etc/doco-cd/github-app-private-key 0600 root root - -"
    "d ${cfg.dataDir} 0700 root root - -"
  ] ++ lib.optional cfg.legacyGithubToken
    "z /etc/doco-cd/github-access-token 0600 root root - -";
}
