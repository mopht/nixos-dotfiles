_:

{
  flake.modules.nixos.pkgs =
    { pkgs, ... }:
    {
      programs.appimage.enable = true;
      programs.appimage.binfmt = true;
      programs.nix-ld.enable = false;
      programs.nix-ld.libraries = with pkgs; [
        libxcb
        libdrm
        libgbm
        libglvnd
        vulkan-loader
        libxkbcommon
        wayland

        glib
        gtk3
        gdk-pixbuf
        pango
        cairo
        harfbuzz
        freetype
        fontconfig
        dbus
        at-spi2-core
        at-spi2-atk
        libcap

        nspr
        nss
        cups
        alsa-lib
        libpulseaudio

        icu
        krb5
        sqlite
        libffi
        expat
        ncurses
        libxcrypt-legacy
        SDL2

        libX11
        libXext
        libXrender
        libXi
        libXtst
        libXrandr
        libXcursor
        libXfixes
        libXcomposite
        libXdamage
        libXxf86vm
        libXScrnSaver
        libSM
        libICE
        libxshmfence
      ];

      environment.systemPackages = with pkgs; [
        material-symbols
        git
        wget
      ];
    };
}
