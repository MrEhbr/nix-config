{
  buildGoModule,
  fetchFromGitHub,
  go-mockery,
}:
buildGoModule rec {
  pname = "sesh";
  version = "2.35.0";
  src = fetchFromGitHub {
    owner = "joshmedeski";
    repo = "sesh";
    rev = "v${version}";
    hash = "sha256-51Qm7Us4+JPscVQwKnilxysYOsLP5U6e4LuhfFCKbGs=";
  };
  nativeBuildInputs = [ go-mockery ];
  preBuild = "mockery";
  proxyVendor = true;
  vendorHash = "sha256-fYp2KFgANRt29jovef7351+1WXvFttTS1hwO4qEsN6E=";
  ldflags = [
    "-s"
    "-w"
    "-X main.version=${version}"
  ];
  meta.mainProgram = "sesh";
}
