{
  lib,
  stdenv,
  fetchurl,
}:
let
  releases = {
    x86_64-linux = {
      target = "x86_64-unknown-linux-musl";
      hash = "sha256-gOyHkHbCyX8zwZ8iYA6jpgvJv2MXA7600Xv7uP6nywE=";
    };
    aarch64-linux = {
      target = "aarch64-unknown-linux-musl";
      hash = "sha256-7YnPzJna0Q0Uf0xSEyMs7/GopK3SGG295l/1YKFvJ6w=";
    };
    x86_64-darwin = {
      target = "x86_64-apple-darwin";
      hash = "sha256-OdXISz4J9EP6OveypUQNUxacQOEyUv2/2P6JIAMarWs=";
    };
    aarch64-darwin = {
      target = "aarch64-apple-darwin";
      hash = "sha256-2pXKVfIjiJqIGhYmNp1idkn7iSlb716RFu6GYBH34xY=";
    };
  };
  inherit (stdenv.hostPlatform) system;
  release = releases.${system} or (throw "Unsupported system: ${system}");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "ty";
  version = "1.4.0";

  src = fetchurl {
    url = "https://github.com/astral-sh/ty/releases/download/${finalAttrs.version}/ty-${release.target}.tar.gz";
    inherit (release) hash;
  };

  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 ty "$out/bin/ty"
    runHook postInstall
  '';

  meta = {
    description = "Python type checker and language server";
    homepage = "https://github.com/astral-sh/ty";
    changelog = "https://github.com/astral-sh/ty/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "ty";
    platforms = builtins.attrNames releases;
  };
})
