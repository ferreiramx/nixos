{ stdenv, pkgs, fetchFromGitHub }:

stdenv.mkDerivation {
  name = "pawsync-hass";
  src = fetchFromGitHub {
            owner = "jasonmeisel";
            repo = "pawsync-hass";
            rev = "c960558aba8f11cb27dc2e2c2e06bff14d9ad0b4";
            sha256 = "rIBl7lBehaEkVC7KQ7P3lF0340bQhL5CdxL7tsk9dcg=";
        };

    installPhase = ''
      mkdir -p $out/custom_components/pawsync
      cp -a ./* $out/custom_components/pawsync/
    '';
}