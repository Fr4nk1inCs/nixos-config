_final: prev: {
  lxgw-fonts = prev.callPackage ./fonts/lxgw-fonts.nix { };
  harmonyos-sans = prev.callPackage ./fonts/harmonyos-sans.nix { };
  vscode-extensions = {
    meta.pyrefly = prev.callPackage ./vscode/pyrefly.nix { };
  }
  // prev.vscode-extensions;
}
