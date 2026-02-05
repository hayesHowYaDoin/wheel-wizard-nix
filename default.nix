{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  patchelf,
  xorg,
  fontconfig,
  icu,
  openssl,
  zlib,
  libglvnd,
}: let
  sources = {
    x86_64-linux = {
      url = "https://github.com/TeamWheelWizard/WheelWizard/releases/download/2.3.4/WheelWizard_Linux";
      hash = "sha256-3he5ovXLMw9WtioPAm6NBY84s0CcG7NcdCt8GoEWPU8=";
    };
    aarch64-linux = {
      url = "https://github.com/TeamWheelWizard/WheelWizard/releases/download/2.3.4/WheelWizard_arm64_Linux";
      hash = "sha256-0EtLad879fih88S/rX7EzBsKfaVOUeI7CQYy61Fa2Jw=";
    };
  };

  currentSource =
    sources.${stdenv.hostPlatform.system}
      or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

  runtimeLibs = [
    stdenv.cc.cc.lib
    xorg.libX11
    xorg.libICE
    xorg.libSM
    xorg.libXi
    xorg.libXcursor
    xorg.libXext
    xorg.libXrandr
    fontconfig
    icu
    openssl
    zlib
    libglvnd
  ];
in
  stdenv.mkDerivation rec {
    pname = "wheel-wizard";
    version = "2.3.4";

    src = fetchurl {
      inherit (currentSource) url hash;
    };

    nativeBuildInputs = [
      makeWrapper
      patchelf
    ];

    dontUnpack = true;

    dontStrip = true;

    installPhase = ''
      runHook preInstall

      install -D -m755 $src $out/libexec/wheel-wizard/wheel-wizard

      # Patch the interpreter for the host system
      patchelf --set-interpreter "$(cat $NIX_CC/nix-support/dynamic-linker)" \
        $out/libexec/wheel-wizard/wheel-wizard

      # Create wrapper that sets LD_LIBRARY_PATH for dlopened native libs
      makeWrapper $out/libexec/wheel-wizard/wheel-wizard $out/bin/wheel-wizard \
        --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}"

      install -D -m644 ${./wheel-wizard.desktop} $out/share/applications/wheel-wizard.desktop
      install -D -m644 ${./icon.png} $out/share/icons/hicolor/256x256/apps/wheel-wizard.png

      runHook postInstall
    '';

    meta = with lib; {
      description = "Mario Kart Wii Mod Manager and Retro Rewind Auto Updater";
      homepage = "https://github.com/TeamWheelWizard/WheelWizard";
      license = licenses.gpl3Plus;
      platforms = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      mainProgram = "wheel-wizard";
    };
  }
