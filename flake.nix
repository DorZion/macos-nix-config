{
  description = "Nix for macOS configuration";

  # the nixConfig here only affects the flake itself, not the system configuration!
  nixConfig = {
    experimental-features = ["nix-command" "flakes"];

    extra-substituters = [
      # Nix community's cache server
      "https://nix-community.cachix.org"
      "https://nvf.cachix.org/"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  # This is the standard format for flake.nix. `inputs` are the dependencies of the flake,
  # Each item in `inputs` will be passed as a parameter to the `outputs` function after being pulled and built.
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    darwin = {
      url = "github:lnl7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mac-app-util = {
      url = "github:hraban/mac-app-util";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    #opencode = {
    #  url = "github:anomalyco/opencode/dev";
    #  inputs.nixpkgs.follows = "nixpkgs";
    #};
  };

  # The `outputs` function will return all the build results of the flake.
  # A flake can have many use cases and different types of outputs,
  # parameters in `outputs` are defined in `inputs` and can be referenced by their names.
  # However, `self` is an exception, this special parameter points to the `outputs` itself (self-reference)
  # The `@` syntax here is used to alias the attribute set of the inputs's parameter, making it convenient to use inside the function.
  outputs = {
    self,
    nixpkgs,
    darwin,
    home-manager,
    nix-index-database,
    mac-app-util,
    ...
  } @ inputs: let
    overlays = {
      nixpkgs.overlays = [
        # Temporary workaround for nixpkgs applying this patch after its
        # changes were already included in the nixos-render-docs source.
        (final: prev: {
          nixos-render-docs = prev.nixos-render-docs.overrideAttrs (old: {
            patches = builtins.filter
              (patch: builtins.baseNameOf (toString patch) != "extend-admonition-support.patch")
              (old.patches or []);
          });
        })
        # curl-cffi 0.15.0 omits the Darwin rpath for curl-impersonate.
        (final: prev: {
          python3Packages = prev.python3Packages.overrideScope (_: pyPrev: {
            curl-cffi = pyPrev.curl-cffi.overrideAttrs (old: {
              postFixup = (old.postFixup or "") + ''
                install_name_tool -add_rpath ${prev.curl-impersonate}/lib "$out"/lib/python*/site-packages/curl_cffi/_wrapper.abi3.so
              '';
            });
          });
        })
#        (final: prev: {
#          opencode = inputs.opencode.packages.${final.system}.default;
#        })
      ];
    };
  in {
    darwinConfigurations.MBP = darwin.lib.darwinSystem {
      system = "aarch64-darwin";
      modules = [
        mac-app-util.darwinModules.default

       ./modules/core.nix
       ./modules/system.nix
       ./modules/brew.nix
       ./modules/users.nix
       overlays

       home-manager.darwinModules.home-manager
       {
         home-manager = {
           sharedModules = [
             mac-app-util.homeManagerModules.default
           ];

           useGlobalPkgs = true;
           useUserPackages = true;

           backupFileExtension = "bak";

           extraSpecialArgs = {inherit inputs;};

           users.dor = import ./home;
         };
        }
      ];
    };
  };
}
