{ lib, poetry2nix, poetry, postgresql, stdenv }:
poetry2nix.mkPoetryApplication {
  pyproject = ./pyproject.toml;
  poetrylock = ./poetry.lock;
  src = lib.cleanSource ./.;
  pwd = ./.;

  inherit poetry;

  # Make sure these packages are missing from runtime closure
  disallowedRequisites = [
    poetry
    postgresql.out
  ]
  # On darwin, nixpkgs' python interpreter itself references clang
  # (via libpython's build config), so the compiler can't be excluded there.
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
    postgresql.stdenv.cc.cc
  ];
}
