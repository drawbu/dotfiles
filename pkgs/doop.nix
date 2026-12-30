{
  lib,
  stdenv,
  stdenvNoCC,
  fetchFromGitHub,
  autoPatchelfHook,
  makeBinaryWrapper,
  makeFontsConf,
  patchelfUnstable,
  runCommand,
  bun,
  nodejs_26,
  chromium,
  dejavu_fonts,
  ghostscript_headless,
  liberation_ttf,
  noto-fonts-color-emoji,
}:
let
  version = "0.21.0";

  src = fetchFromGitHub {
    owner = "doop-design";
    repo = "doop";
    tag = "v${version}";
    hash = "sha256-55y40LGe9a3F3REtg+iqZQ1qh+lKrMXYPKAcEjD64AU=";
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

    outputHash = "sha256-vqBLebM7H0WoQ7w3Hr7vz/OkeCSjLYkbW2ma6KIR3tA=";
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

  # nixpkgs compiles Ghostscript's profiles into the binary, doop needs the file
  cmykProfile = runCommand "default_cmyk.icc" { } ''
    tar -xOf ${ghostscript_headless.src} --wildcards '*/iccprofiles/default_cmyk.icc' > $out
  '';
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
    substituteInPlace server/http/routes/static.ts server/realtime/join.ts \
      --replace-fail "path.join(process.cwd(), 'dist'" "path.join('$out/share/doop/dist'"
    substituteInPlace server/render/cmykProfile.ts \
      --replace-fail /usr/share/color/icc/ghostscript/default_cmyk.icc ${cmykProfile}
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
    cp -R dist generated server shared package.json $out/share/doop
    cp -R ${modules}/production $out/share/doop/node_modules
    chmod -R u+w $out/share/doop/node_modules
    # bun installs the musl builds of native modules too
    find $out/share/doop/node_modules -type d -name '*musl*' -prune -exec rm -rf {} +

    makeWrapper ${lib.getExe nodejs_26} $out/bin/doop \
      --add-flags $out/share/doop/server/index.ts \
      --set NODE_ENV production \
      --set-default CHROME_PATH ${lib.getExe chromium} \
      --set-default GHOSTSCRIPT_PATH ${lib.getExe ghostscript_headless} \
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
