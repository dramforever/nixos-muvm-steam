{
  inputs.nixpkgs.url = "https://nixos.org/channels/nixos-unstable/nixexprs.tar.zst";

  outputs =
    { self, nixpkgs }:
    {
      packages.aarch64-linux =
        import ./. {
          pkgs = nixpkgs.legacyPackages.aarch64-linux;
        }
        // {
          default = self.packages.aarch64-linux.muvm-steam;
        };
    };
}
