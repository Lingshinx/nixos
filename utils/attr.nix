with builtins;
{
  merge = foldl' (a: b: a // b) { };
  filterAttrs =
    f: xs:
    (attrNames xs)
    |> map (name: {
      inherit name;
      value = xs.${name};
    })
    |> filter (attr: f attr.name attr.value)
    |> listToAttrs;
}
