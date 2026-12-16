# Packages written here rather than taken from nixpkgs, under `pkgs.custom`.
final: _: {
  custom = {
    doop = final.callPackage ./doop.nix { };
    helium-browser = final.callPackage ./helium-browser.nix { };
    paper-desktop = final.callPackage ./paper-desktop.nix { };
  };
}
