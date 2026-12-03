{ lib, poetry2nix, libpq, runCommandCC, stdenv }:

let env = poetry2nix.mkPoetryEnv { projectDir = ./.; };
in if stdenv.hostPlatform.isDarwin then
  env
else
  runCommandCC "subdirectory-test"
  {
    PSYCOPG_IMPL = "python";
    LD_LIBRARY_PATH = lib.makeLibraryPath [ libpq ];
  } ''
    '${env}/bin/python' -c 'import psycopg'
    touch "$out"
  ''
