{ pkgs, ... }:

let
  # Shared between Steam and Lutris
  gamingPkgs = pkgs: with pkgs; [
    winetricks
    gamescope
    mangohud
  ];

  gamingLibs = pkgs: with pkgs; [
    # Missing libraries needed by specific launchers (EA App, Ubisoft, Epic)
    libnghttp2
    libidn2
    rtmpdump
    libpsl
    krb5
    keyutils
  ];
in
{
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;

    package = pkgs.steam.override {
      extraPkgs = gamingPkgs;
      extraLibraries = gamingLibs;
    };
  };

  programs.gamemode.enable = true;

  environment.systemPackages = [
    (pkgs.lutris.override {
      extraPkgs = pkgs: (gamingPkgs pkgs) ++ [
        pkgs.wineWow64Packages.stagingFull  # Wine for non-Steam games
      ];
      extraLibraries = gamingLibs;
    })

    pkgs.discord
  ];

  # Needed for 32-bit games under Wine (Steam enables this too, but being explicit is harmless)
  hardware.graphics.enable32Bit = true;
}
