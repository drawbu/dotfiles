# Zed dev extension with its grammar prebuilt, since Zed only compiles
# grammars on a manual install.
{
  lib,
  stdenvNoCC,
  fetchgit,
  pkgsCross,
}:
let
  manifest = lib.importTOML ./extension/extension.toml;
  grammar = fetchgit {
    url = manifest.grammars.freemarker.repository;
    inherit (manifest.grammars.freemarker) rev;
    hash = "sha256-CecpE8WgPvYlZRMe/1vEbCZZvo3XkrDtE81S32PHCpQ=";
  };
  cc = pkgsCross.wasi32.stdenv.cc;
in
stdenvNoCC.mkDerivation {
  pname = "zed-${manifest.id}";
  inherit (manifest) version;
  src = ./extension;
  nativeBuildInputs = [ cc ];

  # Matches Zed's own build, minus the WASI startup files: tree-sitter rejects
  # their imports.
  buildPhase = ''
    mkdir grammars
    ${cc.targetPrefix}cc -fPIC -shared -Os -nostartfiles -Wl,--no-entry \
      -Wl,--export=tree_sitter_freemarker \
      -o grammars/freemarker.wasm -I ${grammar}/src ${grammar}/src/parser.c
  '';
  installPhase = "cp -r . $out";
}
