# PX4 v1.18 dev shell for macOS, run with `nix-shell`
let
  pkgs = (builtins.getFlake "nixpkgs").legacyPackages.${builtins.currentSystem};
in
# NoCC: use Xcode's compiler, not Nix's
pkgs.mkShellNoCC {
  packages = with pkgs; [
    (ccache.overrideAttrs { doCheck = false; }) # its tests fail with newer clang
    cmake
    dfu-util # bootloader flashing
    flock
    gcc-arm-embedded-13
    genromfs
    kconfig-frontends
    ninja
    pkg-config

    # Python
    python3
    python3Packages.tkinter
    python3Packages.venvShellHook

    pixi # Gazebo
  ];

  CC = "/usr/bin/clang";
  CXX = "/usr/bin/clang++";

  venvDir = ".venv";
  _OLD_VIRTUAL_PATH = ""; # keep Nix tools on PATH
  postVenvCreation = "pip install -r Tools/setup/requirements.txt";

  # Raise the open file limit, then load Gazebo
  preShellHook = ''
    ulimit -S -n 2048
    eval "$(pixi shell-hook --shell bash --locked --manifest-path Tools/setup/macos/pixi.toml)"
  '';
}
