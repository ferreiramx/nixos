# Account that mugendramon uses to run Roaring Raid's checks over SSH.
# No password and no sudo; "restrict" limits the key to running commands.
{ pkgs, ... }: {
  users.groups.rr-remote.gid = 1500;
  users.users.rr-remote = {
    isNormalUser = true;
    uid = 1500;
    group = "rr-remote";
    home = "/var/lib/rr-remote";
    shell = pkgs.bash;
    openssh.authorizedKeys.keys = [
      "restrict ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPS96HXcjy2vF2fdNaxVBSAco4s3+ramanIg2qldbwzJ rr-remote"
    ];
  };
}
