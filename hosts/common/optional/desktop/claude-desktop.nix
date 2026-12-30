# Claude Desktop, repackaged for Linux by github:aaddrick/claude-desktop-debian.
# The FHS variant lets MCP servers launched via npx/uvx/docker find their
# binaries. Update with: nix flake update claude-desktop
{ inputs, pkgs, ... }:
let
  # buildFHSEnv runs bwrap with --die-with-parent by default. `niri msg action
  # spawn` (what the quickshell launcher uses) keeps its intermediate fork alive
  # until the app's systemd scope exists, so bwrap ties PDEATHSIG to that
  # short-lived process and is SIGKILLed when niri lets it exit: the app dies
  # before its first log line. Launches from a terminal survive because the
  # shell stays alive as bwrap's parent.
  claude-desktop = inputs.claude-desktop.packages.${pkgs.system}.claude-desktop-fhs.override (old: {
    buildFHSEnv = args: old.buildFHSEnv (args // { dieWithParent = false; });
  });
in {
  environment.systemPackages = [
    # Chromium only autodetects a keyring on desktops it knows (GNOME, KDE, ...).
    # On niri it falls back to plaintext ("basic_text"), so the app reports no
    # system keyring. Point it at the Secret Service (gnome-keyring) explicitly;
    # the launcher passes CLAUDE_PASSWORD_STORE through as --password-store.
    (pkgs.symlinkJoin {
      name = "claude-desktop-wrapped";
      paths = [ claude-desktop ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/claude-desktop \
          --set-default CLAUDE_PASSWORD_STORE gnome-libsecret
      '';
    })
  ];
}
