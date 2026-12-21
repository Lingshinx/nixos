final: prev: {
  sparkle = prev.sparkle.overrideAttrs (oldAttrs: {
    postFixup =
      (oldAttrs.postFixup or "")
      +
      /*
      bash
      */
      ''
        target="$out/share/sparkle/resources/sidecar/mihomo"
        rm -f "$target"
        ln -s /run/wrappers/bin/mihomo "$target"
      '';
  });
}
