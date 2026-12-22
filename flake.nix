{
  description = "OCF Print Billing System";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-26.11/nixexprs.tar.zst";
    systems.url = "github:nix-systems/default/main";
    ocflib = {
      url = "github:ocf/ocflib/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      systems,
      ocflib,
      ...
    }:
    let
      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          overlays = [ ocflib.overlays.default ];
        };
      forAllSystems = fn: nixpkgs.lib.genAttrs (import systems) (system: fn (pkgsFor system));
    in
    {
      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);

      packages = forAllSystems (
        pkgs:
        let
          timestamp = builtins.readFile (
            pkgs.runCommand "timestamp" { } ''
              date --date='@${toString self.lastModified}' --iso-8601=minutes > $out
            ''
          );

          enforcer = pkgs.callPackage ./default.nix { };
        in
        {
          image = pkgs.dockerTools.streamLayeredImage {
            name = "ocf-enforcer";
            created = timestamp;
            mtime = timestamp;

            contents = with pkgs; [
              busybox
            ];

            extraCommands = ''
              mkdir -m 1777 tmp
            '';

            config = {
              WorkingDir = "/";
              Cmd = [
                (pkgs.lib.getExe enforcer)
              ];
            };
          };
        }
      );
    };
}
