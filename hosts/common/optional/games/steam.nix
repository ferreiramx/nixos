{ pkgs, ... }:
{
  programs.steam = {
    enable = true;
    # GE-Proton11-10+ carries the ACE anti-cheat fixes Arknights: Endfield needs.
    # Pinned ahead of the locked nixpkgs-unstable (GE-Proton11-5); drop the override once it catches up.
    extraCompatPackages = [
      (pkgs.unstable.proton-ge-bin.overrideAttrs (finalAttrs: _: {
        version = "GE-Proton11-11";
        src = pkgs.fetchzip {
          url = "https://github.com/GloriousEggroll/proton-ge-custom/releases/download/${finalAttrs.version}/${finalAttrs.version}-x86_64.tar.gz";
          hash = "sha256-3tVgf83IkteFtVo/bHd4yG1xCtPeuW8FXaTrHOLjvKQ=";
        };
      }))
    ];
  };
}
