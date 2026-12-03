{ poetry2nix, python311 }:

poetry2nix.mkPoetryApplication {
  python = python311;
  projectDir = ./.;
}
