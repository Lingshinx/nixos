let
  inherit (builtins)
    readDir
    attrNames
    length
    split
    elem
    elemAt
    listToAttrs
    isString
    isList
    typeof
    ;
  inherit (import ./attr.nix) filterAttrs;
  inherit (import ./str.nix) removeSuffix;
  list =
    pred: dir:
    readDir dir
    |> filterAttrs pred
    |> attrNames
    |> map (name: "${toString dir}/${name}");
  last = list: elemAt list (length list - 1);
  basename = filename: last (split "/" filename);
  except = exceptions: list (name: type: !(elem name exceptions));
  mapName =
    f: list:
    list
    |> map (file: rec {
      name = basename file |> removeSuffix ".nix";
      value = f name file;
    })
    |> listToAttrs;
  mapImport = f: list: mapName (_: file: import file |> f) list;
in
{
  list = {
    all = list (name: type: type == "regular" || type == "directory");
    files = list (name: type: type == "regular");
    dirs = list (name: type: type == "directory");
    inherit except;
    exceptDefault = except [ "default.nix" ];
  };
  inherit mapImport mapName;
  basename =
    filename:
    if isString filename then
      basename filename
    else if isList filename then
      map basename filename
    else
      throw "function basename applied to ${typeof filename}";
}
