{ poetry2nix, python311, runCommand }:
let
  env = poetry2nix.mkPoetryEnv {
    projectDir = ./.;
    python = python311;
  };
in
runCommand "mutmut-test" { } ''
  ${env}/bin/mutmut --help > $out
''
