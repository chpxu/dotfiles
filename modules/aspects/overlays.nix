{ inputs, lib, ... }:
{
  den.aspects.overlays = {
    nixos = _: {
      nixpkgs.overlays = [
        inputs.cachy.overlays.pinned
        # (import "${
        #   builtins.fetchTarball {
        #     url = "https://github.com/active-group/openconnect-sso/archive/master.tar.gz";
        #     sha256 = "sha256:08cqd40p9vld1liyl6qrsdrilzc709scyfghfzmmja3m1m7nym94";
        #   }
        # }/overlay.nix")
        # Source: https://github.com/darkone-linux/darkone-nixos-framework/commit/85861f7fc026a82bda847d90e82ec5fc97b466b3
        (
          final: _prev:
          let
            # Use Logseq DB
            pname = "logseq";
            version = "2.0.2";

            src = final.fetchurl {
              url = "https://github.com/logseq/logseq/releases/download/${version}/Logseq-linux-x86_64-${version}.AppImage";
              hash = "sha256-EzVyVib2y/vzsAt3Q6YDVtLX2tEjzwC7+XSpvu9VaHA=";

            };

            # Extracted tree: source of the `.desktop` entry and the hicolor icons.
            contents = final.appimageTools.extract { inherit pname version src; };

            inherit (final.lib) licenses sourceTypes;
          in
          {

            logseq = final.appimageTools.wrapType2 {
              inherit pname version src;

              # Upstream `.desktop` points to `Exec=Logseq` (inner binary); repoint it to
              # the `logseq` wrapper exposed by wrapType2, and copy the icons.
              extraInstallCommands = ''
                install -Dm444 ${contents}/logseq.desktop $out/share/applications/logseq.desktop
                 substituteInPlace $out/share/applications/${pname}.desktop \
                --replace-fail 'Exec=AppRun' 'Exec=logseq'
                cp -r ${contents}/usr/share/icons $out/share/
              '';

              meta = {
                description = "Privacy-first, open-source knowledge base (official AppImage)";
                homepage = "https://logseq.com";
                license = licenses.agpl3Only;
                sourceProvenance = [ sourceTypes.binaryNativeCode ];
                platforms = [ "x86_64-linux" ];
                mainProgram = "logseq";
              };
            };
          }

        )
        # UIpdate typst-preview for nvim
        (
          final: _prev:
          let
            pname = "typst-preview.nvim";
            version = "1.5.0";

            src = final.fetchFromGitHub {
              owner = "chomosuke";
              repo = "typst-preview.nvim";
              rev = "1c2e19486397be1c580b560fc50ee36abe329c46";
              hash = "sha256-UTugVfydwGTmf5RomQ0R72Yf6fSz8gGeY/fg51qW454=";
            };

          in
          {

            typst-preview = final.vimPlugins.typst-preview-nvim.overrideAttrs {
              inherit pname version src;
            };
          }

        )
        (final: prev: {
          openconnect = prev.callPackage (
            {
              lib,
              stdenv,
              fetchFromGitLab,
              pkg-config,
              autoreconfHook,
              gnutls,
              p11-kit,
              openssl,
              useOpenSSL ? true,
              gmp,
              libxml2,
              stoken,
              zlib,
              pcsclite,
              vpnc-scripts,
              xdg-utils,
              useDefaultExternalBrowser ?
                stdenv.hostPlatform.isLinux && stdenv.buildPlatform == stdenv.hostPlatform,
            }:

            stdenv.mkDerivation {
              pname = "openconnect";
              version = "9.21";

              src = fetchFromGitLab {
                owner = "openconnect";
                repo = "openconnect";
                rev = "8b702bf2dbaf11302ed98629214b1df5d50a12aa";
                hash = "sha256-Jtd4cIR6BWSQPmLm8UOvlEcC1g6QlMgFw/aM7cokOCw=";
              };

              outputs = [
                "out"
                "dev"
              ];

              configureFlags = [
                "--with-vpnc-script=${vpnc-scripts}/bin/vpnc-script"
                "--disable-nls"
                "--without-openssl-version-check"
              ];

              buildInputs = [
                gmp
                libxml2
                stoken
                zlib
              ]
              ++ [ (if useOpenSSL then openssl else gnutls) ]
              ++ lib.optionals stdenv.hostPlatform.isLinux [
                p11-kit
                pcsclite
              ]
              ++ lib.optional useDefaultExternalBrowser xdg-utils;

              nativeBuildInputs = [
                pkg-config
                autoreconfHook
              ];

              meta = {
                description = "VPN Client for Cisco's AnyConnect SSL VPN";
                homepage = "https://www.infradead.org/openconnect/";
                license = lib.licenses.lgpl21Only;
                maintainers = with lib.maintainers; [
                  tricktron
                  pentane
                ];
                platforms = lib.platforms.unix;
                mainProgram = "openconnect";
              };
            }
          ) { };
        })
        (final: prev: {
          vimPlugins = prev.vimPlugins.extend (
            vfinal: vprev: {
              neogen = vprev.neogen.overrideAttrs (old: {
                version = "custom";
                src = final.fetchFromGitHub {
                  owner = "chpxu";
                  repo = "neogen";
                  rev = "73e3a9d7131cdf83b86f9a17b3382ef087c60269";
                  hash = "sha256-ZWk8pLIfS2Zstg7IU5kg+yZ1LmYAL5Fzj+xr+QSllQY=";
                };
              });
            }
          );
        })
        #(final: prev: {
        #  ladybird = prev.ladybird.overrideAttrs (old: rec {
        #    src = final.fetchFromGitHub {
        #      owner = "LadybirdBrowser";
        #      repo = "ladybird";
        #      rev = "0be55a57cc07ed258362c631a13a10bb4f6d707a";
        #      hash = "sha256-KIwlRGKI+wcYiHmfRzat9wQKM7kCYogFrKpCIqAEidA=";
        #    };
        #
        #  buildInputs = old.buildInputs ++ [
        #    prev.llvmPackages.libc-full
        #  ];
        #  cmakeFlags = old.cmakeFlags ++ ["-DLLVM_LIBC_INCLUDE_DIR=${prev.llvmPackages.libc-full.dev}/include"];
        #
        #cargoDeps = prev.rustPlatform.fetchCargoVendor {
        #  inherit src;
        #  pname = "ladybird";
        #  version = "2026.47.8";
        #    hash = "sha256-fYqoQxHodl7DJMfjp3S000CF8kFSD996LTH3dKg7Dtw=";
        #  };
        #
        #    postPatch = ''
        #      sed -i '/iconutil/d' UI/CMakeLists.txt
        #
        #      substituteInPlace Meta/CMake/rust_crate.cmake \
        #        --replace-fail 'set(RUSTC_TARGET_FLAGS -Dwarnings ' 'set(RUSTC_TARGET_FLAGS '
        #
        #      substituteInPlace Meta/CMake/check_for_dependencies.cmake \
        #        --replace-fail libavcodec-ladybird libavcodec \
        #        --replace-fail libavutil-ladybird libavutil \
        #        --replace-fail libswresample-ladybird libswresample
        #
        #      perl -0pi -e \
        #        's/find_package\(ICU 78\.[0-9]+ EXACT REQUIRED COMPONENTS data i18n uc\)/find_package(ICU ${prev.icu78.version} EXACT REQUIRED COMPONENTS data i18n uc)/ or die "ICU dependency not found\n"' \
        #        Meta/CMake/check_for_dependencies.cmake
        #
        #      cp -r ${prev.pdfjs}/share/pdf.js pdfjs
        #      chmod -R u+w pdfjs
        #      patch -d pdfjs -p1 < Meta/CMake/vcpkg/overlay-ports/pdfjs/0001-ladybird-embed.patch
        #
        #      substituteInPlace Meta/CMake/lagom_install_options.cmake \
        #        --replace-fail "\''${CMAKE_INSTALL_BINDIR}" "bin" \
        #        --replace-fail "\''${CMAKE_INSTALL_LIBDIR}" "lib"
        #    ''
        #    + prev.lib.optionalString final.stdenv.hostPlatform.isDarwin ''
        #      substituteInPlace Services/RequestServer/main.cpp \
        #        --replace-fail '@NIX_CA_BUNDLE@' '${prev.cacert}/etc/ssl/certs/ca-bundle.crt'
        #    '';
        #
        #    preConfigure = ''
        #      mkdir -p build/Caches
        #      cmakeFlagsArray+=("-DLADYBIRD_CACHE_DIR=$PWD/build/Caches")
        #
        #      mkdir build/Caches/HSTSPreload
        #      cp ${prev.chromium-hsts-preload-list}/share/chromium-hsts-preload-list/transport_security_state_static.json build/Caches/HSTSPreload
        #    '';
        #  });
        #})

      ];
    };
  };
}
