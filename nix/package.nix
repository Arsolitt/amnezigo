{
  lib,
  buildGoModule,
  src,
  version,
  commit,
}:

buildGoModule {
  pname = "amnezigo";
  # Keep default package version in flake.nix in sync with the latest release tag.
  inherit version src;

  vendorHash = "sha256-AIUnogMBxwiujD0pJxDXjt20j1yNQ5tcSvJu2fwJLl4=";

  subPackages = [ "cmd/amnezigo" ];

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X github.com/Arsolitt/amnezigo/internal/buildinfo.Version=${version}"
    "-X github.com/Arsolitt/amnezigo/internal/buildinfo.Commit=${commit}"
  ];

  # Default buildGoModule checkPhase only tests subPackages; Amnezigo's root
  # package holds the business logic and tests (which expect the repo root).
  checkPhase = ''
    runHook preCheck
    go test ./...
    runHook postCheck
  '';

  # Mirror the attribution layout of the release Docker image.
  postInstall = ''
    mkdir -p $out/share/doc/amnezigo
    cp LICENSE NOTICE $out/share/doc/amnezigo/
    cp -r licenses $out/share/doc/amnezigo/licenses
  '';

  meta = {
    description = "CLI and Go library for generating AmneziaWG configurations";
    homepage = "https://github.com/Arsolitt/amnezigo";
    license = lib.licenses.gpl3Only;
    mainProgram = "amnezigo";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
}
