{
  removeSuffix =
    suf: str:
    let
      len = builtins.stringLength;
      sub = builtins.substring;
      strLen = len str;
      sufLen = len suf;
      strSuf = sub (strLen - sufLen) sufLen str;
    in
    if strLen >= sufLen && strSuf == suf then sub 0 (strLen - sufLen) str else str;
}
