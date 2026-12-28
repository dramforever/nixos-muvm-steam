{ pkgs ? import ./flake-lock-nixpkgs.nix {} }:

pkgs.lib.packagesFromDirectoryRecursive {
  inherit (pkgs) callPackage newScope;
  directory = ./packages;
}
