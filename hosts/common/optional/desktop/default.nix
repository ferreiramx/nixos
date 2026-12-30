{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    arandr
    viewnior
    gotop
    scrot
  ];
  programs.file-roller.enable = true;
  programs.thunar = {
    enable = true;
    plugins = with pkgs.xfce; [
      thunar-volman
      thunar-archive-plugin
      tumbler
    ];
  };

  fonts.fontDir.enable = true;
  fonts.packages = with pkgs;[
    source-code-pro
    source-sans-pro
    nerd-fonts.sauce-code-pro
    font-awesome
    material-design-icons
    material-symbols
    roboto
    jost
  ];
}
