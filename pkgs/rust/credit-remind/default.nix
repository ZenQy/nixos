{
  source,
  lib,
  pkg-config,
  sqlite,
  rustPlatform,
}:

rustPlatform.buildRustPackage {
  inherit (source) pname version src;
  cargoLock.lockFile = source.extract."Cargo.lock";

  doCheck = false;
  nativeBuildInputs = [
    pkg-config
  ];
  buildInputs = [
    sqlite
  ];
  cargoBuildFlags = [
    "--locked"
  ];

  postInstall = ''
    cd static
    find . -type f -exec install -Dm644 {} "$out/share/{}" \;
  '';

  meta = {
    description = "信用卡还款提醒";
    homepage = "https://github.com/ZenQy/credit-remind";
    license = lib.licenses.mit;
    maintainers = [
      {
        name = "ZenQy";
        email = "zenqy.qin@gmail.com";
      }
    ];
    platforms = lib.platforms.linux;
  };
}
