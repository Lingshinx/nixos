{
  lib,
  stdenvNoCC,
  fetchurl,
  withAccessibility ? false,
  withExtras ? false,
  withTemplates ? true,
}: let
  version = "0.2.0";
  release = "https://github.com/whereareiam/forgejo-github-theme/releases/download/${version}";
  sourceRev = "bf44cc21574c344f66088a53d2bd6215fa3bade7";
  fetchBundle = name: hash:
    fetchurl {
      url = "${release}/theme-github-${name}.tar.gz";
      inherit hash;
    };
  base = fetchBundle "base" "sha256-VkK7rNKQ8WnH1Fv6IUn9cVNkwXxnkYpD3KjeQeFbUlE=";
  fonts = fetchBundle "fonts" "sha256-bmrEQoJJCkHPNVPeXmry1GdxpCFb1sW1KszIKoYBqeA=";
  accessibility = fetchBundle "accessibility" "sha256-CANA8wDogF0OpkhK3an3A8gBGEy9hWKCNunSt3yglRI=";
  extras = fetchBundle "extras" "sha256-2ux/UtQMsbj2eN/Tvyy2pgdhEK6glRG1STnzrrvNDik=";
  templates = fetchBundle "templates" "sha256-8OGw6Madutf5zVeRyT3t0EkmdqO9Z7P7WkSdk8uMyk0=";
  licenseFile = fetchurl {
    url = "https://raw.githubusercontent.com/whereareiam/forgejo-github-theme/${sourceRev}/LICENSE";
    hash = "sha256-xx0jnfkXJvxRnG63LTGOxlggYnIysveWIZ6H3PNdCrQ=";
  };
  noticeFile = fetchurl {
    url = "https://raw.githubusercontent.com/whereareiam/forgejo-github-theme/${sourceRev}/NOTICE";
    hash = "sha256-98ynqjSNU5ksdaHIyXJeQ09QSKMT2lQMlHjZdrmoa18=";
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
      tar -xzf ${fonts} -C "$custom/public"
      ${lib.optionalString withAccessibility ''
        tar -xzf ${accessibility} -C "$custom/public/assets/css"
      ''}
      ${lib.optionalString withExtras ''
        tar -xzf ${extras} -C "$custom/public/assets/css"
      ''}
      ${lib.optionalString withTemplates ''
        templateDir="$out/share/forgejo-github-theme-templates"
        mkdir -p "$templateDir"
        tar -xzf ${templates} -C "$templateDir"
        templateDir17="$out/share/forgejo-github-theme-templates-forgejo17"
        cp -R "$templateDir" "$templateDir17"
        patch -d "$templateDir17" -p1 < ${./forgejo-github-theme-forgejo-17.patch}
        # Forgejo 17 changed the diff metadata, pagination and file tree together.
        # Use its built-in diff renderer inside the themed PR and commit pages.
        rm "$templateDir17/templates/repo/diff/box.tmpl"
      ''}
      install -m 644 ${licenseFile} "$out/share/licenses/forgejo-github-theme/LICENSE"
      install -m 644 ${noticeFile} "$out/share/licenses/forgejo-github-theme/NOTICE"
      runHook postInstall
    '';

    meta = {
      description = "GitHub-inspired themes for Forgejo";
      homepage = "https://github.com/whereareiam/forgejo-github-theme";
      license = [lib.licenses.asl20 lib.licenses.ofl];
      platforms = lib.platforms.all;
    };
  }
