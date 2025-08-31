{ pkgs, ... }: {
  services.desktopManager.plasma6.enable = true;
  environment.systemPackages = with pkgs; [
    kdePackages.krohnkite
    kdePackages.karousel
#    graphite-kde-theme
#    pitch-black
  ];
}
