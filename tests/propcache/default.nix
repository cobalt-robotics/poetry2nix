{ poetry2nix, python311, runCommand }:
let
  env = poetry2nix.mkPoetryEnv {
    python = python311;
    projectDir = ./.;
  };
in
runCommand "propcache-test" { } ''
  ${env}/bin/python -c 'import propcache; print(propcache.__version__)' > $out
''
