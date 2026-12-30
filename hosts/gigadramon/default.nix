{ inputs, pkgs, ... }: {
  imports =
    [
      # Hardware
      ./hardware-configuration.nix

      # Global Settings
      ../common/global

      # Optional settings enabled on this machine
      ../common/optional/hardware/monitoring

      # Hpme Assistant
      ../common/optional/homeassistant

      # Self-Hosted Services
      # ../common/optional/server/actualbudget
      ../common/optional/server/blocky
      
      # Users for this machine
      ../common/users/aferreira
      ../common/users/rr-remote
    ];

  networking.hostName = "gigadramon";
  time.timeZone = "America/Mexico_City";
  i18n.defaultLocale = "en_US.utf8";

  home-manager.extraSpecialArgs = {
    vars = {
      hostName = "gigadramon";
      class = "headless";
    };
  };

  services.vscode-server.enable = true;


  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.05"; # Did you read the comment?
}
