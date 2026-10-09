{
  description = "TwoStones nixos configuration";

  inputs = {
    systems.url = "github:nix-systems/default";
    blueprint = {
      url = "github:numtide/blueprint";
      inputs.systems.follows = "systems";
    };

    nixpkgs = {
      url = "github:NixOS/nixpkgs/nixos-unstable";
    };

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
      url = "github:nix-community/home-manager";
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

    cursor = {
      url = "github:omarcresp/cursor-flake/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    matlab-nix = {
      #url = "git+file:///home/twostone/Projects/matlab-nix";
      url = "github:halbachj/matlab-nix/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # nix-xilinx = {
    #   url = "path:./vendor/nix-xilinx";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    ed-digilent-adept = {
      url = "path:/home/twostone/Projects/ed_digilent_adept";
      flake = false;
    };
  };
  outputs = inputs:
    inputs.blueprint {
      inherit inputs;
      nixpkgs = {
        # Load overlays
        overlays = [
          inputs.nur.overlays.default
          # inputs.nix-xilinx.overlays.default
          (final: prev: {
            vivado = prev.vivado.override {
              extraPkgs = pkgs: [pkgs.ncurses5Compat];
              # if your nixpkgs uses a different name, try: pkgs.ncurses5Compat
            };
          })
          (final: prev: {
            xorg =
              prev.xorg
              // {
                lndir = prev.lndir;
              };
          })
          (final: prev: {
            python314Packages = prev.python314Packages.overrideScope (
              _pyFinal: pyPrev: {
                pandas-stubs = pyPrev.pandas-stubs.overridePythonAttrs (old: {
                  pytestFlags =
                    (old.pytestFlags or [])
                    ++ [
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
              extraPkgs = pkgs: [pkgs.libxkbfile];
            };
          })
          (final: prev: {
            brial = prev.brial.overrideAttrs (old: {
              patches = (old.patches or []) ++ [ ./packages/brial-gcc16.patch ];
            });
          })
          (final: prev: {
            zotero = inputs.nixpkgs-zotero.legacyPackages.${final.system}.zotero;
          })
          (final: prev: {
            grantlee = prev.grantlee.overrideAttrs (old: {
              patches = (old.patches or [ ]) ++ [ ./packages/grantlee-cxx20-template-id.patch ];
            });
          })
          (final: prev: {
            # uhd 4.11: SoapyUHD doesn't implement the new pure virtual
            # get_stream_info(), and uhd's dev output fails to install
            # log_add_impl.hpp (included by log_add.hpp).
            soapyuhd = prev.soapyuhd.overrideAttrs (old: {
              patches = (old.patches or [ ]) ++ [ ./packages/soapyuhd-uhd-4.11.patch ];
              env = (old.env or { }) // {
                NIX_CFLAGS_COMPILE = "-I${./overlay-data/uhd-log-add-impl}";
              };
            });
          })
          (final: prev: {
            # qa_fastnoise.test_001_real_laplacian_moments fails
            # deterministically: fastnoise_source_f uses an LFSR with a fixed
            # seed, and the sample variance is 1.9929... vs 2 at places=2.
            # Patch re-wraps gnuradio with the tolerance relaxed to places=1.
            gnuradio = prev.gnuradio.override {
              unwrapped = prev.gnuradio.unwrapped.overrideAttrs (old: {
                patches =
                  (old.patches or [])
                  ++ [ ./packages/gnuradio-qa-fastnoise-variance-tolerance.patch ];
              });
            };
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
          (final: prev: {
            # dms-shell 1.6.2: IconThemeService.qml calls GSettings.getCmd()
            # without importing GSettings.js, so the icon theme probe throws
            # ReferenceError and DMS's icon theme chain never builds: every
            # themed app icon (Firefox, Arduino IDE, ...) falls back to a
            # letter. Fixed upstream after 1.6.2; mirror that fix here.
            dms-shell = prev.dms-shell.overrideAttrs (old: {
              postPatch =
                (old.postPatch or "")
                + ''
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
          ];
        };
      };
    };
}
