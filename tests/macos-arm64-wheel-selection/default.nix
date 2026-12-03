{ poetry2nix, python3, runCommand, lib, stdenv }:
let
  py = poetry2nix.mkPoetryPackages {
    python = python3;
    projectDir = ./.;
    preferWheels = true;
  };
  
  # Check if the correct wheel was selected for the platform
  selectedWheel = py.python.pkgs.maturin.src.name or "unknown";
  
  # Expected wheel names based on platform
  expectedWheel = 
    if stdenv.hostPlatform.isDarwin && stdenv.hostPlatform.isAarch64 then
      # The multi-platform wheel that includes arm64
      "maturin-0.14.14-py3-none-macosx_10_9_x86_64.macosx_11_0_arm64.macosx_10_9_universal2.whl"
    else if stdenv.hostPlatform.isDarwin && stdenv.hostPlatform.isx86_64 then
      # Could be either the x86_64-only wheel or the universal wheel
      # Both should work on x86_64 macOS
      "maturin-0.14.14-py3-none-macosx_10_7_x86_64.whl"
    else if stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64 then
      "maturin-0.14.14-py3-none-manylinux_2_17_aarch64.manylinux2014_aarch64.musllinux_1_1_aarch64.whl"
    else if stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isx86_64 then
      "maturin-0.14.14-py3-none-manylinux_2_12_x86_64.manylinux2010_x86_64.musllinux_1_1_x86_64.whl"
    else
      "maturin-0.14.14.tar.gz";  # Source distribution as fallback
      
  isWheelCorrect = 
    # For Darwin x86_64, either the specific x86_64 wheel or the universal wheel is acceptable
    if stdenv.hostPlatform.isDarwin && stdenv.hostPlatform.isx86_64 then
      (selectedWheel == expectedWheel) || 
      (selectedWheel == "maturin-0.14.14-py3-none-macosx_10_9_x86_64.macosx_11_0_arm64.macosx_10_9_universal2.whl")
    else
      selectedWheel == expectedWheel;
      
in
assert py.python.pkgs.maturin.src.isWheel or false; 
assert isWheelCorrect;
runCommand "macos-arm64-wheel-selection" { } ''
  echo "Platform: ${stdenv.system}"
  echo "Selected wheel: ${selectedWheel}"
  echo "Expected wheel: ${expectedWheel}"
  touch $out
''