# Zed extension with its grammars prebuilt, since Zed only compiles grammars on
# a manual install. `grammars` maps each grammar name to its `src/` parent.
{
  lib,
  stdenvNoCC,
  pkgsCross,
}:
{
  id,
  version,
  src,
  grammars,
  postPatch ? "",
}:
let
  cc = pkgsCross.wasi32.stdenv.cc;
in
stdenvNoCC.mkDerivation {
  pname = "zed-${id}";
  inherit version src postPatch;
  nativeBuildInputs = [ cc ];

  # Matches Zed's own build, minus the WASI startup files: tree-sitter rejects
  # their imports.
  buildPhase = ''
    mkdir grammars
    # A remote Zed server only knows the languages listed here.
    languages=$(printf '"%s", ' languages/*)
    sed -i "/^schema_version/a languages = [''${languages%, }]" extension.toml
    ${lib.concatStrings (
      lib.mapAttrsToList (name: grammar: ''
        ${cc.targetPrefix}cc -fPIC -shared -Os -nostartfiles -Wl,--no-entry \
          -Wl,--export=tree_sitter_${name} \
          -o grammars/${name}.wasm -I ${grammar}/src ${grammar}/src/*.c
      '') grammars
    )}
  '';
  installPhase = "cp -r . $out";
}
