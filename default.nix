{ pkgs }:
pkgs.flutter.buildFlutterApplication {
  pname = "vpn-control-web";
  version = "0.3.3";
  src = pkgs.lib.fileset.toSource {
    root = ./.;
    fileset = pkgs.lib.fileset.unions [
      ./lib
      ./assets
      ./web
      ./test
      ./pubspec.yaml
      ./pubspec.lock
      ./analysis_options.yaml
    ];
  };
  pubspecLock = pkgs.lib.importJSON ./pubspec.lock.json;
  targetFlutterPlatform = "web";
  # Some nixpkgs builders expand the flags array as a scalar and drop all
  # but the first argument. Pass the offline flag directly.
  buildPhase = ''
    runHook preBuild
    mkdir -p build/flutter_assets/fonts
    flutter build web --release --no-web-resources-cdn
    runHook postBuild
  '';
  postInstall = ''
    grep -q '"useLocalCanvasKit":[[:space:]]*true' "$out/flutter_bootstrap.js"
    test -s "$out/canvaskit/canvaskit.js"
    test -s "$out/canvaskit/canvaskit.wasm"
    for font in Regular Medium Bold; do
      test -s "$out/assets/assets/fonts/Roboto-$font.ttf"
    done
  '';
  doCheck = true;
  checkPhase = ''
    dart format --output=none --set-exit-if-changed lib test
    flutter analyze --no-pub
    flutter test --no-pub
  '';
  meta = {
    description = "Private Flutter web dashboard for vpn-control";
    license = pkgs.lib.licenses.mit;
    platforms = pkgs.lib.platforms.linux;
  };
}
