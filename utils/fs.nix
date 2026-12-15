let
  inherit (builtins)
    readDir
    attrNames
    elem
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
  except = exceptions: list (name: type: !(elem name exceptions));
  mapName =
    f: list:
    list
    |> map (file: rec {
      name = baseNameOf file |> removeSuffix ".nix";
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
  baseNameOf =
    filename:
    if isString filename then
      baseNameOf filename
    else if isList filename then
      map baseNameOf filename
    else
      throw "function baseNameOf applied to ${typeof filename}";
}
