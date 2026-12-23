{
  lib,
  callPackage,
  fetchgit,
}:
let
  manifest = lib.importTOML ./extension/extension.toml;
in
callPackage ../zed-extension.nix { } {
  inherit (manifest) id version;
  src = ./extension;
  grammars.freemarker = fetchgit {
    url = manifest.grammars.freemarker.repository;
    inherit (manifest.grammars.freemarker) rev;
    hash = "sha256-CecpE8WgPvYlZRMe/1vEbCZZvo3XkrDtE81S32PHCpQ=";
  };
}
