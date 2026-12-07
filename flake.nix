{
  description = "Inspecteur: system monitor.";

  # The binary cache that the CI fills: nix run and nix develop download what it already built.
  nixConfig = {
    extra-substituters = ["https://cache.froment.software"];
    extra-trusted-public-keys = ["homelab-cache-1:ZaUHSv8slKsAKc9kd0AGI8p1HUjUumfho7ShgUVlnUg="];
  };

  inputs = {
    # The toolkit, at the submodule's commit: a flake fetched from GitHub is a tarball without submodules
    # (gui_toolkit docs/toolbox.md, "The flake's toolkit"). Real flake input so inspecteur reuses its cached
    # trame-native library and pinned Formula straight from cache.froment.software without running Cargo here.
    gui_toolkit = {
      url = "github:sachahjkl/trame/a1e58d5360375aed27e1c9bb47add2b238206710";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.git-hooks.follows = "git-hooks";
    };
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.2605";
    git-hooks = {
      url = "https://flakehub.com/f/cachix/git-hooks.nix/0.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    git-hooks,
    gui_toolkit,
    ...
  }: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    inherit (pkgs) lib;

    inherit (gui_toolkit.packages.${system}) formula;
    trameNative = gui_toolkit.packages.${system}.native;

    runtime = with pkgs; [
      vulkan-loader
      mesa
      libxkbcommon
      wayland
      libx11
      libxcb
      libxcb-cursor
      fontconfig
      freetype
      dbus
      curl # trame:http opens libcurl at run time: the updates, and the live check's DevTools WebSocket
    ];

    # APP_VERSION of src/main.fm
    version = let
      line = lib.findFirst (lib.hasPrefix "APP_VERSION ::") "" (lib.splitString "\n" (builtins.readFile ./src/main.fm));
    in
      builtins.head (builtins.match ''APP_VERSION +:: "([^"]+)".*'' line);

    # inspecteur, built from this tree as a release is: inspecteurtool build release.
    inspecteur = pkgs.stdenv.mkDerivation {
      pname = "inspecteur";
      inherit version;
      src = lib.fileset.toSource {
        root = ./.;
        fileset =
          lib.fileset.difference (lib.fileset.unions [
            ./src
            ./tools/inspecteurtool
            ./assets
            ./i18n
            ./docs/configuration.md
            ./flake.nix
            ./LICENSE
            ./THIRD-PARTY-NOTICES
            ./README.md
            ./CHANGELOG.md
          ])
          ./src/md;
      };
      # (the toolkit from its input; TRAME_NATIVE_PREBUILT hands trame build_native the cached .#native library directly)
      postUnpack = ''
        mkdir -p $sourceRoot/ext
        cp -r ${gui_toolkit} $sourceRoot/ext/gui_toolkit
        chmod -R u+w $sourceRoot/ext/gui_toolkit
      '';

      TRAME_NATIVE_PREBUILT = trameNative;
      nativeBuildInputs = [formula pkgs.clang pkgs.lld pkgs.autoPatchelfHook];
      buildInputs = [pkgs.fontconfig pkgs.freetype pkgs.stdenv.cc.cc.lib];
      # what it opens with dlopen goes in its RUNPATH; the Vulkan driver is the system's (/run/opengl-driver)
      runtimeDependencies = runtime;
      NIX_ENFORCE_PURITY = 0;

      buildPhase = ''
        runHook preBuild
        mkdir -p build
        formula build --emit-obj \
          --collection trame=ext/gui_toolkit/src \
          --collection vendor=ext/gui_toolkit/vendor \
          tools/inspecteurtool -o build/inspecteurtool.o
        cc -no-pie build/inspecteurtool.o -lm -ldl -lpthread -o build/inspecteurtool
        rm -f build/inspecteurtool.o
        ./build/inspecteurtool build release
        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall
        install -Dm755 build/inspecteur $out/bin/inspecteur
        # the desktop entry (Categories=System;Monitor;, an action per section) and the logo in the hicolor theme, as
        # `inspecteur setup` writes them for a user
        ./build/inspecteurtool desktop_files $out
        install -Dm644 -t $out/share/doc/inspecteur LICENSE THIRD-PARTY-NOTICES README.md CHANGELOG.md
        runHook postInstall
      '';

      meta = {
        description = "System monitor";
        license = lib.licenses.mit;
        platforms = [system];
        mainProgram = "inspecteur";
      };
    };

    preCommitCheck = git-hooks.lib.${system}.run {
      package = pkgs.prek;
      src = ./.;
      hooks = {
        alejandra.enable = true;
        deadnix.enable = true;
        statix.enable = true;
      };
    };
  in {
    packages.${system} = {
      inherit inspecteur formula;
      trame-native = trameNative;
      default = inspecteur;
    };
    apps.${system}.default = {
      type = "app";
      program = "${inspecteur}/bin/inspecteur";
    };
    checks.${system} = {
      pre-commit = preCommitCheck;
      inherit inspecteur;
    };
    formatter.${system} = pkgs.alejandra;

    devShells.${system}.default = pkgs.mkShell {
      # (sway: inspecteurtool live and bench)
      # (dbus: sway starts its session bus with dbus-run-session; the one of the system would load the shell's libdbus)
      packages = [formula] ++ (with pkgs; [clang lld libwebp sway dbus]) ++ preCommitCheck.enabledPackages;
      buildInputs = [pkgs.fontconfig];
      shellHook =
        preCommitCheck.shellHook
        + ''
          export LD_LIBRARY_PATH=${lib.makeLibraryPath runtime}
          export XDG_DATA_DIRS="${pkgs.mesa}/share''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}"
          export TRAME_NATIVE_PREBUILT=${trameNative}
          export TRAME_TEST_LAVAPIPE=${pkgs.mesa}/share/vulkan/icd.d/lvp_icd.x86_64.json
        '';
    };
  };
}
