{ pkgs, ... }: 
{
  environment.systemPackages = with pkgs; [
    (vivaldi.override {
      commandLineArgs = [
        "--ozone-platform=wayland"
        "--enable-features=UseOzonePlatform"
        "--enable-wayland-ime"
      ];
    })
    vivaldi-ffmpeg-codecs
    widevine-cdm
  ];
}
