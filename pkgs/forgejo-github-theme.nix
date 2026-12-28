{
  lib,
  stdenvNoCC,
  fetchurl,
  withAccessibility ? false,
  withExtras ? false,
  withTemplates ? true,
}: let
  version = "2.0.2";
  release = "https://github.com/whereareiam/forgejo-github-theme/releases/download/${version}";
  sourceRev = "a4e01d56d9787ddcf30def2de4230ee5d494f6ed";
  fetchBundle = name: hash:
    fetchurl {
      url = "${release}/theme-github-${name}.tar.gz";
      inherit hash;
    };
  base = fetchBundle "base" "sha256-X2TzZSATqZOUGfp5CMy0Um+he8gi4qiMUn6me4mIeJY=";
  accessibility = fetchBundle "accessibility" "sha256-yLiTGuAVqK+i2iUSPidekbVbM0k6Ljs+qjX3ORZ092A=";
  extras = fetchBundle "extras" "sha256-zGQRJrBlDtJ5VzC3oKPPbeJR47WDjTc4ZUStzNSuJXg=";
  templates = fetchBundle "templates" "sha256-+68AtlD5QoQgGJ7N2JHuGtwRAD1qnGTF30F8UA7dzuY=";
  licenseFile = fetchurl {
    url = "https://raw.githubusercontent.com/whereareiam/forgejo-github-theme/${sourceRev}/LICENSE";
    hash = "sha256-xx0jnfkXJvxRnG63LTGOxlggYnIysveWIZ6H3PNdCrQ=";
  };
  noticeFile = fetchurl {
    url = "https://raw.githubusercontent.com/whereareiam/forgejo-github-theme/${sourceRev}/NOTICE";
    hash = "sha256-9KmzHATWDEus72kyh10oxNJ/Uz6359r67MkzHpAT+20=";
  };
in
  stdenvNoCC.mkDerivation {
    pname = "forgejo-github-theme";
    inherit version;
    dontUnpack = true;

    installPhase = ''
      runHook preInstall
      custom="$out/share/forgejo-github-theme"
      mkdir -p "$custom/public/assets/css" "$out/share/licenses/forgejo-github-theme"
      tar -xzf ${base} -C "$custom/public/assets/css"
      ${lib.optionalString withAccessibility ''
        tar -xzf ${accessibility} -C "$custom/public/assets/css"
      ''}
      ${lib.optionalString withExtras ''
        tar -xzf ${extras} -C "$custom/public/assets/css"
      ''}
      ${lib.optionalString withTemplates ''
        mkdir -p "$out/share/forgejo-github-theme-templates"
        tar -xzf ${templates} -C "$out/share/forgejo-github-theme-templates"
      ''}
      install -m 644 ${licenseFile} "$out/share/licenses/forgejo-github-theme/LICENSE"
      install -m 644 ${noticeFile} "$out/share/licenses/forgejo-github-theme/NOTICE"
      runHook postInstall
    '';

    meta = {
      description = "GitHub-inspired themes for Forgejo";
      homepage = "https://github.com/whereareiam/forgejo-github-theme";
      license = [lib.licenses.asl20] ++ lib.optional withTemplates lib.licenses.mit;
      platforms = lib.platforms.all;
    };
  }
