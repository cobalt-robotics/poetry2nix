{ poetry2nix, python311, runCommand }:
let
  env = poetry2nix.mkPoetryEnv {
    projectDir = ./.;
    python = python311;
  };
in
runCommand "click-test" { } ''
  ${env}/bin/python -c 'import click'
  touch $out
''
