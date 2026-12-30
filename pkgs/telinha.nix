{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeDesktopItem,
  copyDesktopItems,
  glib,
  libGL,
  libportal,
  pipewire,
  libX11,
  libXext,
  libXfixes,
  libXcursor,
  libXi,
  libXinerama,
  libXrandr,
  libXrender,
  libxcb,
  libxkbcommon,
  wayland,
  libva,
  libjpeg_turbo,
}: let
  runtimeLibraries = [
    libGL libX11 libXext libXfixes libXcursor libXi libXinerama libXrandr
    libXrender libxcb libxkbcommon wayland libva libjpeg_turbo
  ];
in
  stdenv.mkDerivation rec {
    pname = "telinha";
    version = "3.11.4";
    src = fetchurl {
      url = "https://github.com/RshaCuDeVidro/telinha/releases/download/v${version}/telinha-linux-x86_64";
      hash = "sha256-OUzQLoaFIHrzHM7Q+9V3aUStrV8XwSEzgI3xywO4nWY=";
    };

    icon = fetchurl {
      url = "https://raw.githubusercontent.com/RshaCuDeVidro/telinha/d6c111d3ccd3cdfef9d82c3942af7bbabdbbc829/assets/icon.png";
      hash = "sha256-kOARfbmqcvTw7z8JmcyFOuHptQ4+2JHbhgbFj+27akg=";
    };
    dontUnpack = true;
    nativeBuildInputs = [autoPatchelfHook copyDesktopItems];
    buildInputs = [glib libGL libportal pipewire libX11 libXext libXfixes];
    runtimeDependencies = map lib.getLib runtimeLibraries;
    postFixup = ''
      patchelf --add-rpath /run/opengl-driver/lib "$out/bin/telinha"
    '';

    installPhase = ''
      runHook preInstall
      install -Dm755 "$src" "$out/bin/telinha"
      install -Dm644 "$icon" "$out/share/icons/hicolor/256x256/apps/telinha.png"
      runHook postInstall
    '';
    desktopItems = [
      (makeDesktopItem {
        name = "telinha";
        desktopName = "telinha";
        exec = "telinha %u";
        icon = "telinha";
        categories = ["Network" "VideoConference"];
        mimeTypes = ["x-scheme-handler/telinha"];
      })
    ];
    meta = {
      description = "Low-latency group screen sharing";
      homepage = "https://github.com/RshaCuDeVidro/telinha";
      license = lib.licenses.mit;
      mainProgram = "telinha";
      platforms = ["x86_64-linux"];
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
    };
  }
