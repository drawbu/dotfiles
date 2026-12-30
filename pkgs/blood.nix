{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  autoPatchelfHook,
  makeBinaryWrapper,
  curl,
  gitMinimal,
  installAgentSkills,
  llvmPackages_23,
  writableTmpDirAsHomeHook,
}:
let
  version = "0.0.28";
  llvm = llvmPackages_23;

  # the wrapped bintools come before lld, which only adds wasm-ld
  tools = [
    llvm.clang
    llvm.bintools
    llvm.lld
    llvm.llvm
    curl
    gitMinimal
  ];

  std = fetchFromGitHub {
    owner = "anomalyco";
    repo = "blood";
    tag = "v${version}";
    sparseCheckout = [ "std" ];
    hash = "sha256-pEkxR4grMXQtQPjlmE9ysDDjdR/7PvEcrczt1Jnh6uo=";
  };
in
stdenv.mkDerivation {
  pname = "blood";
  inherit version;

  src = fetchurl {
    url = "https://github.com/anomalyco/blood/releases/download/v${version}/blood-${version}-linux-x86_64.tar.gz";
    hash = "sha256-ZyL0jsBAcBdZXAU5aCB3EyOFYHcQ8WV+N2aISmSDNls=";
  };
  sourceRoot = ".";

  nativeBuildInputs = [
    autoPatchelfHook
    installAgentSkills
    makeBinaryWrapper
    writableTmpDirAsHomeHook
  ];

  # blood only accepts a std-store sealed by the exact same executable.
  # installPhase patches it, then seals: keep fixupPhase from modifying it after.
  dontAutoPatchelf = true;
  dontPatchELF = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 -t $out/libexec/blood blood blood-dev
    install -Dm644 -t $out/share/licenses/blood LICENSE THIRD-PARTY-NOTICES.md UNICODE-LICENSE.txt
    # read by `blood guide` and `blood rewrite`, looked up beside the executable
    mkdir $out/libexec/blood/share
    cp -r share/guide share/migrations $out/libexec/blood/share

    autoPatchelf --no-recurse $out/libexec/blood
    for bin in blood blood-dev; do
      makeWrapper $out/libexec/blood/$bin $out/bin/$bin \
        --set-default BLOOD_LIBLLVM ${lib.getLib llvm.libllvm}/lib/libLLVM.so \
        --suffix PATH : ${lib.makeBinPath tools}
    done

    # replaces the std-store of the release, sealed by the unpatched executable
    mkdir src
    cp -r --no-preserve=mode ${std}/std src
    echo 'Workspace { members: ["std"] }' > src/workspace.blood
    (cd src && $out/bin/blood build --std-store $out/libexec/blood/std-store)
    runHook postInstall
  '';

  meta = {
    description = "Systems programming language compiling to native code and WebAssembly";
    homepage = "https://blood-lang.org";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "blood";
    platforms = [ "x86_64-linux" ];
  };
}
