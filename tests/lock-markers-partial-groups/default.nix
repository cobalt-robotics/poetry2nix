{ poetry2nix, python311, runCommand }:
let
  # tzdata (required by faker) is locked with groups = ["main", "dev"] and
  # markers = { dev = "sys_platform == \"win32\"" }. The missing `main` entry
  # means "always installed", so tzdata must be present on every platform.
  env = poetry2nix.mkPoetryEnv {
    python = python311;
    projectDir = ./.;
  };
in
runCommand "lock-markers-partial-groups-test" { } ''
  ${env}/bin/python -c 'import faker, tzdata'
  touch $out
''
