{
  systemd.tmpfiles.rules = [
    "d /etc/doco-cd 0700 root root - -"
    # The secret files are installed by hand; enforce metadata only.
    "z /etc/doco-cd/1password-credentials.json 0600 999 999 - -"
    "z /etc/doco-cd/doco-cd-connect-token 0600 root root - -"
    "z /etc/doco-cd/github-access-token 0600 root root - -"
    "d /home/shahvirb/docker-data/doco-cd 0700 root root - -"
  ];
}
