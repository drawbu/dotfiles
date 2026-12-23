# Packages written here rather than taken from nixpkgs, under `pkgs.custom`.
final: _: {
  custom = {
    blood = final.callPackage ./blood.nix { };
    doop = final.callPackage ./doop.nix { };
    helium-browser = final.callPackage ./helium-browser.nix { };
    zed-freemarker-sql = final.callPackage ./zed-freemarker-sql { };
    zed-postgres = final.callPackage ./zed-postgres { };
  };
}
