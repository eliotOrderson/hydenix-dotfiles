{ pkgs }:

let
  inherit (pkgs) lib;

  isArchiveUrl =
    url:
    lib.hasSuffix ".tar.gz" url
    || lib.hasSuffix ".tgz" url
    || lib.hasSuffix ".zip" url
    || lib.hasSuffix ".tar.xz" url;

  mkReleaseBin =
    {
      pname,
      version,
      url,
      sha256,
      binName ? pname,
      binPath ? null,
      installName ? pname,
      isArchive ? null,
      postInstall ? "",
      nativeBuildInputs ? [ ],
      buildInputs ? [ ],
      meta ? { },
      dontStrip ? false,
    }:
    let
      archive = if isArchive != null then isArchive else isArchiveUrl url;
      binaryCheck =
        if binPath != null then
          ''
            BIN_PATH="${binPath}"
          ''
        else
          ''
            BIN_PATH=$(find . -type f -name "${binName}" -print -quit)
          '';
    in
    pkgs.stdenvNoCC.mkDerivation {
      inherit
        pname
        version
        meta
        dontStrip
        ;
      src = pkgs.fetchurl ({ inherit url sha256; } // lib.optionalAttrs (!archive) { name = binName; });
      unpackPhase = ''
        runHook preUnpack

        ${
          if archive then
            ''
              unpackFile "$src"
            ''
          else
            ''
              cp "$src" "./${binName}"
            ''
        }

        runHook postUnpack
      '';
      sourceRoot = ".";
      dontBuild = true;
      nativeBuildInputs = [ pkgs.installShellFiles ] ++ nativeBuildInputs;
      inherit buildInputs;
      installPhase = ''
        runHook preInstall

        mkdir -p "$out/bin"
        ${binaryCheck}
        if [ -z "$BIN_PATH" ] || [ ! -f "$BIN_PATH" ]; then
          echo "===================================================="
          echo "ERROR: Binary '${binName}' not found."
          echo "Current directory contents:"
          ls -R .
          echo "===================================================="
          exit 1
        fi
        install -D -m755 "$BIN_PATH" "$out/bin/${installName}"
        ${postInstall}

        runHook postInstall
      '';
    };
in

{
  uv = mkReleaseBin rec {
    pname = "uv";
    version = "0.11.21";
    url = "https://releases.astral.sh/github/uv/releases/download/${version}/uv-x86_64-unknown-linux-musl.tar.gz";
    sha256 = "9dadff5b9e7b1d2d011e41852a1cbca713d9d5d88194f2eb6bd240fa4fb0a719";
    binName = "uv";
    postInstall = ''
      install -m755 uv-x86_64-unknown-linux-musl/uvx $out/bin/uvx
      $out/bin/${pname} --generate-shell-completion zsh > _uv
      installShellCompletion --zsh _uv
    '';
  };

  nodejs = mkReleaseBin rec {
    pname = "nodejs";
    version = "26.15.1";
    url = "https://nodejs.org/dist/v${version}/node-v${version}-linux-x64.tar.xz";
    sha256 = "382e7f8a496c242fcfa2063d23d7904cb5b0629a6cb059e26548f047511e41ae";
    binName = "node";
    binPath = "node-v${version}-linux-x64/bin/node";
    installName = "node";
    dontStrip = true;
    nativeBuildInputs = [ pkgs.autoPatchelfHook ];
    buildInputs = [ pkgs.stdenv.cc.cc.lib ];
    postInstall = ''
      nodeRoot="node-v${version}-linux-x64"
      mkdir -p "$out/lib"
      cp -a "$nodeRoot/lib/node_modules" "$out/lib/"
      cp -a "$nodeRoot/include" "$out/"
      cp -a "$nodeRoot/share" "$out/"
      install -D -m644 "$nodeRoot/LICENSE" "$out/share/doc/node/LICENSE"
      for tool in "$nodeRoot"/bin/*; do
        [ "$(basename "$tool")" = "node" ] && continue
        cp -a "$tool" "$out/bin/"
      done
    '';
    meta = {
      description = "Event-driven I/O framework for the V8 JavaScript engine";
      homepage = "https://nodejs.org";
      license = lib.licenses.mit;
      mainProgram = "node";
      platforms = [ "x86_64-linux" ];
    };
  };
}
