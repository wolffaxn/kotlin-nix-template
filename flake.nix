{
  description = "Kotlin example project built with Nix and Gradle";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      forAllSystems =
        f:
        nixpkgs.lib.genAttrs supportedSystems (
          system:
          let
            pkgs = nixpkgs.legacyPackages.${system};
            jdk = pkgs.jdk21_headless;
            gradle = pkgs.gradle_8.override {
              java = jdk;
              javaToolchains = [ jdk ];
            };
          in
          f {
            inherit
              system
              pkgs
              jdk
              gradle
              ;
          }
        );
    in
    {
      packages = forAllSystems (
        {
          pkgs,
          jdk,
          gradle,
          ...
        }:
        let
          kotlin-nix-template = pkgs.stdenv.mkDerivation (finalAttrs: {
            pname = "kotlin-nix-template";
            version = "0.1.0";

            src = pkgs.lib.cleanSource ./.;

            nativeBuildInputs = [
              gradle
              pkgs.makeWrapper
            ];

            mitmCache = gradle.fetchDeps {
              inherit (finalAttrs) pname;
              pkg = finalAttrs.finalPackage;
              data = ./deps.json;
            };

            # Required for the mitm-cache proxy inside the Darwin sandbox
            __darwinAllowLocalNetworking = true;

            gradleFlags = [
              "-Dfile.encoding=utf-8"
              "-Porg.gradle.java.installations.auto-download=false"
            ];

            gradleBuildTask = ":app:installDist";

            doCheck = true;
            gradleCheckTask = ":app:test";

            installPhase = ''
              runHook preInstall

              mkdir -p $out/share/${finalAttrs.pname} $out/bin
              cp -r app/build/install/app/{bin,lib} $out/share/${finalAttrs.pname}/
              rm -f $out/share/${finalAttrs.pname}/bin/app.bat

              makeWrapper $out/share/${finalAttrs.pname}/bin/app $out/bin/${finalAttrs.pname} \
                --set JAVA_HOME ${jdk}

              runHook postInstall
            '';

            meta = {
              description = "Kotlin example project built with Nix and Gradle";
              homepage = "https://github.com/wolffaxn/kotlin-nix-template";
              license = pkgs.lib.licenses.mit;
              mainProgram = "kotlin-nix-template";
              platforms = pkgs.lib.platforms.unix;
            };
          });
        in
        {
          inherit kotlin-nix-template;
          default = kotlin-nix-template;
        }
      );

      apps = forAllSystems (
        { system, pkgs, ... }:
        let
          pkg = self.packages.${system}.kotlin-nix-template;
        in
        {
          default = {
            type = "app";
            program = pkgs.lib.getExe pkg;
          };
          update-deps = {
            type = "app";
            program = "${pkg.mitmCache.updateScript}";
          };
        }
      );

      devShells = forAllSystems (
        {
          pkgs,
          jdk,
          gradle,
          ...
        }:
        {
          default = pkgs.mkShell {
            packages = [
              jdk
              gradle
            ];

            JAVA_HOME = "${jdk}";
          };
        }
      );
    };
}
