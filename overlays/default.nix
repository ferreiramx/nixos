{ inputs, outputs }:
{
  # Adds my custom packages
  additions = final: _prev: import ../pkgs { pkgs = final; };

  # Modifies existing packages
  modifications = final: prev: {
    qtile = prev.qtile.unwrapped.override (old: {
      propagatedBuildInputs = (old.propagatedBuildInputs or [ ]) ++ (with final.python3Packages; [
        dbus-next
      ]);
    });
    # waybar = prev.waybar.overrideAttrs(oldAttrs: {
    #   mesonFlags = oldAttrs.mesonFlags ++ [ "-Dexperimental=true" ];
    # });

    # Use claude-code from unstable, with a vendored manifest so we can track
    # upstream releases without waiting for nixpkgs to bump it.
    # Refresh with: ./overlays/claude-code/update.sh
    claude-code = ((import inputs.nixpkgs-unstable {
      system = prev.system;
      config.allowUnfree = true;
    }).claude-code).override {
      manifest = final.lib.importJSON ./claude-code/manifest.json;
    };
  };
}
