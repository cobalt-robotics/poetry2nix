{ pkgs, poetry2nix, python311 }:

poetry2nix.mkPoetryApplication {
  python = python311;
  projectDir = ./.;
  pythonImportsCheck = [ "gobject_introspection_test" ];

  buildInputs = [ pkgs.libnotify ];
  nativeBuildInputs = [ pkgs.gobject-introspection ];
}
