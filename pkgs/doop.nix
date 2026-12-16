{
  lib,
  stdenv,
  stdenvNoCC,
  fetchFromGitHub,
  autoPatchelfHook,
  makeBinaryWrapper,
  makeFontsConf,
  patchelfUnstable,
  bun,
  nodejs_26,
  chromium,
  dejavu_fonts,
  liberation_ttf,
  noto-fonts-color-emoji,
}:
let
  version = "0.19.0";

  src = fetchFromGitHub {
    owner = "doop-design";
    repo = "doop";
    tag = "v${version}";
    hash = "sha256-Mns3rKDpbqyDWGCA0f3ivWDRPTlTxddbVm8VhDklva0=";
  };

  # `full` builds the client, `production` ships with the server.
  # Fixed-output: bump the hash with the version.
  modules = stdenvNoCC.mkDerivation {
    pname = "doop-node-modules";
    inherit version src;

    nativeBuildInputs = [ bun ];

    dontConfigure = true;
    dontFixup = true;

    buildPhase = ''
      runHook preBuild
      export HOME=$TMPDIR
      bun install --frozen-lockfile --ignore-scripts --no-progress
      mkdir -p $out
      cp -R node_modules $out/full
      rm -rf node_modules
      bun install --frozen-lockfile --ignore-scripts --no-progress --production
      cp -R node_modules $out/production
      runHook postBuild
    '';

    dontInstall = true;

    outputHash = "sha256-edjwUSQ92+FqfDSlwNbEDQqusWqcAz03AjVvqle/dj8=";
    outputHashMode = "recursive";
  };

  # what screenshots and PDF exports fall back to, as in the upstream image
  fonts = makeFontsConf {
    fontDirectories = [
      dejavu_fonts
      liberation_ttf
      noto-fonts-color-emoji
    ];
  };
in
stdenv.mkDerivation {
  pname = "doop";
  inherit version src;

  nativeBuildInputs = [
    autoPatchelfHook
    # stdenv's patchelf 0.15 corrupts sharp's prebuilt libvips
    patchelfUnstable
    makeBinaryWrapper
    bun
    nodejs_26
  ];

  # sharp's prebuilt libvips
  buildInputs = [ (lib.getLib stdenv.cc.cc) ];

  postPatch = ''
    substituteInPlace server/routes/static.ts server/buildId.ts \
      --replace-fail "path.join(process.cwd(), 'dist'" "path.join('$out/share/doop/dist'"
  '';

  buildPhase = ''
    runHook preBuild
    cp -R ${modules}/full node_modules
    chmod -R u+w node_modules
    patchShebangs node_modules
    bun run build
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/doop
    cp -R dist server shared package.json $out/share/doop
    cp -R ${modules}/production $out/share/doop/node_modules
    chmod -R u+w $out/share/doop/node_modules
    # bun installs the musl builds of native modules too
    find $out/share/doop/node_modules -type d -name '*musl*' -prune -exec rm -rf {} +

    makeWrapper ${lib.getExe nodejs_26} $out/bin/doop \
      --add-flags $out/share/doop/server/index.ts \
      --set NODE_ENV production \
      --set-default CHROME_PATH ${lib.getExe chromium} \
      --set-default FONTCONFIG_FILE ${fonts}
    runHook postInstall
  '';

  passthru = { inherit modules; };

  meta = {
    description = "Multiplayer design canvas for humans and AI agents";
    homepage = "https://github.com/doop-design/doop";
    license = lib.licenses.agpl3Only;
    mainProgram = "doop";
    platforms = [ "x86_64-linux" ];
  };
}
