let
  flakeLock = builtins.fromJSON (builtins.readFile ./flake.lock);
  root = flakeLock.nodes."${flakeLock.root}";
  nixpkgsLocked = flakeLock.nodes."${root.inputs.nixpkgs}".locked;

  nixpkgsTarball = fetchTarball {
    inherit (nixpkgsLocked) url;
    sha256 = nixpkgsLocked.narHash;
  };
in
assert flakeLock.version == 7;
import nixpkgsTarball
