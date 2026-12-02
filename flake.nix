{
  description = "TwoStones nixos configuration";

  inputs = {
    systems.url = "github:nix-systems/default";
    blueprint = {
      url = "github:numtide/blueprint";
      inputs.systems.follows = "systems";
    };

    nixpkgs = {
      url = "github:NixOS/nixpkgs/nixos-26.05";
    };

    # OpenCode v2 is required for TUI plugins such as opencode-latex.
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    nixpkgs-zotero.url = "github:NixOS/nixpkgs/nixos-25.11";

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-facter-modules = {
      url = "github:nix-community/nixos-facter-modules";
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hermes-agent = {
      url = "github:NousResearch/hermes-agent";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ghostty = {
      url = "github:ghostty-org/ghostty";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    spicetify-nix = {
      url = "github:gerg-l/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    anvim = {
      url = "github:halbachj/anvim/main";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nvf.follows = "nvf";
    };

    nix-flatpak = {
      url = "github:gmodena/nix-flatpak";
    };

    nix-craftapps = {
      url = "github:olafkfreund/nix-craftapps";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    cursor = {
      url = "github:omarcresp/cursor-flake/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    matlab-nix = {
      #url = "git+file:///home/twostone/Projects/matlab-nix";
      url = "github:halbachj/matlab-nix/master";
    };

    # OpenVSP is not packaged in nixpkgs; see github.com/halbachj/nix-openvsp.
    openvsp = {
      url = "github:halbachj/nix-openvsp";
    };

    # uav2xp (this UAS-to-X-Plane pipeline), built from the checkout on cobble.
    # `git+file` rather than `path:` so a rebuild follows the working tree
    # (including uncommitted changes) without a `nix flake update`.
    uav2xp = {
      # Private repository, fetched over ssh with the read-only deploy key on
      # the cobble host (wired through `programs.ssh` in its configuration).
      # After pushing, run `nix flake update uav2xp` to move the pin.
      url = "git+ssh://git@github.com/EirSpace-Ireland/UAV2XPlane.git?ref=feat/openvsp-import";
    };
  };
  outputs =
    inputs:
    inputs.blueprint {
      inherit inputs;
      nixpkgs = {
        # Load overlays
        overlays = [
          inputs.nur.overlays.default
          # Use OpenCode v2 from the lock-pinned unstable package set.
          (final: prev: {
            opencode = inputs.nixpkgs-unstable.legacyPackages.${final.system}.opencode;
          })
          (final: prev: {
            xorg = prev.xorg // {
              lndir = prev.lndir;
            };
          })
          # JetBrains removes old Toolbox releases from their CDN; 26.05's pin
          # (3.1.0.62320) 404s and its src is baked into buildFHSEnve internally,
          # so we rebuild the package against the current release.
          (final: prev: {
            jetbrains-toolbox =
              let
                version = "3.8.1.88030";
                src = final.fetchzip {
                  url = "https://download.jetbrains.com/toolbox/jetbrains-toolbox-${version}.tar.gz";
                  hash = "sha256-OsuSgC22E2hurQCEnev8GA8hQWLaxg6hclPYHm8crWc=";
                };
              in
              final.buildFHSEnv {
                pname = "jetbrains-toolbox";
                inherit version;
                runScript = "${src}/bin/jetbrains-toolbox --update-failed";
                multiPkgs =
                  pkgs:
                  with pkgs;
                  [
                    icu
                    libappindicator-gtk3
                  ]
                  ++ final.appimageTools.defaultFhsEnvArgs.multiPkgs pkgs;
                extraInstallCommands = ''
                  install -Dm0644 ${src}/bin/jetbrains-toolbox.desktop -t $out/share/applications
                  install -Dm0644 ${src}/bin/toolbox-tray-color.png -t $out/share/pixmaps/jetbrains-toolbox.png
                '';
                meta = (prev.jetbrains-toolbox.meta or { }) // {
                  mainProgram = "jetbrains-toolbox";
                };
              };
          })
          (final: prev: {
            python314Packages = prev.python314Packages.overrideScope (
              _pyFinal: pyPrev: {
                pandas-stubs = pyPrev.pandas-stubs.overridePythonAttrs (old: {
                  pytestFlags = (old.pytestFlags or [ ]) ++ [
                    "-W"
                    "ignore::pytest.PytestRemovedIn10Warning"
                  ];
                });
              }
            );
          })
          (final: prev: {
            cursor = prev.appimageTools.wrapType2 {
              pname = "cursor";
              version = "3.7.27";
              src = final.fetchurl {
                url = "https://downloads.cursor.com/production/e48ee6102a199492b0c9964699bf011886708ba3/linux/x64/Cursor-3.7.27-x86_64.AppImage";
                hash = "sha256-Vl8fvq5eBIM4HB3V0RnutjEJQDIEYPt0OhZMdEhxPbk=";
              };
              extraPkgs = pkgs: [ pkgs.libxkbfile ];
            };
          })
          (final: prev: {
            zotero = inputs.nixpkgs-zotero.legacyPackages.${final.system}.zotero;
          })
          (final: prev: {
            # binutils 2.46 ld.bfd rejects the zig-built libghostty-vt static
            # archive ("overlapping FDEs"); lld links it fine.
            herdr = prev.herdr.overrideAttrs (old: {
              env = (old.env or { }) // {
                NIX_CFLAGS_LINK = "-fuse-ld=lld";
              };
              nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.lld ];
            });
          })
          (final: prev:
            let
              inherit (prev.lib) optionalAttrs versionAtLeast;
            in
            {
              # dms-shell 1.6.2: IconThemeService.qml calls GSettings.getCmd()
              # without importing GSettings.js, so the icon theme probe throws
              # ReferenceError and DMS's icon theme chain never builds: every
              # themed app icon (Firefox, Arduino IDE, ...) falls back to a
              # letter. Fixed upstream after 1.6.2; mirror that fix here.
              # The file (and bug) does not exist before 1.6, so only patch then.
              dms-shell = prev.dms-shell.overrideAttrs (old: optionalAttrs (versionAtLeast old.version "1.6") {
                postPatch = (old.postPatch or "") + ''
                  substituteInPlace ../quickshell/Services/IconThemeService.qml \
                    --replace-fail 'import qs.Common' 'import "../Common/GSettings.js" as GSettings
                  import qs.Common'
                '';
              });
            })
        ];
        # Pretty standard stuff set by default, but making it explicit
        config = {
          allowBroken = false;
          allowUnsupportedSystem = false;
          allowUnfree = true;
          permittedInsecurePackages = [
            "pnpm-10.29.2"
            "electron-40.10.5"
          ];
        };
      };
    };
}
