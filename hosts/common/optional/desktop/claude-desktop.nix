# Claude Desktop, repackaged for Linux by github:aaddrick/claude-desktop-debian.
# The FHS variant lets MCP servers launched via npx/uvx/docker find their
# binaries. Update with: nix flake update claude-desktop
{ inputs, pkgs, ... }:
let
  claude-desktop = inputs.claude-desktop.packages.${pkgs.system}.claude-desktop-fhs;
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
