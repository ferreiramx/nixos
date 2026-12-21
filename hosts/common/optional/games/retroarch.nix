{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    (wrapRetroArch {
      cores = [
        libretro.mgba
        libretro.pcsx2
        libretro.snes9x
        libretro.citra
        libretro.dosbox
        libretro.sameboy
        libretro.dolphin
        libretro.desmume
        libretro.nestopia
        libretro.pcsx-rearmed
        libretro.parallel-n64
        libretro.swanstation
        libretro.beetle-psx-hw
      ];
    })
  ];
}
