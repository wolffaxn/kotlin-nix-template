# AGENTS.md

## Project Overview

`kotlin-nix-template` is a minimal template repository for building, testing, and packaging a Kotlin JVM application using Gradle and Nix Flakes.

- **Language & Runtime:** Kotlin `1.9.22` (`org.jetbrains.kotlin.jvm`) targeting Java 21 (`jdk21_headless` in Nix, `JavaLanguageVersion.of(21)` in Gradle).
- **Build Tooling:** Gradle 8 (`8.8` via wrapper; `gradle_8` in Nix) with Kotlin DSL (`*.gradle.kts`), version catalog (`gradle/libs.versions.toml`), and the `application` plugin (`mainClass = "org.example.AppKt"`).
- **Nix & Dev Environment:** Flake-based packaging (`flake.nix`, `nixpkgs/nixos-unstable`) supporting `x86_64-linux`, `aarch64-linux`, `x86_64-darwin`, and `aarch64-darwin`, offline Gradle builds via `gradle.fetchDeps` (`mitmCache` + `deps.json`), and a dev shell activated automatically via `.envrc` (`direnv`).
- **CI/CD & Ownership:** GitHub Actions CI (`.github/workflows/ci.yml`) runs Gradle (`./gradlew check :app:installDist`) and Nix (`nix flake check`, `nix build`) on `main` pushes and PRs with SHA-pinned actions and least-privilege permissions; `.github/dependabot.yml` tracks `github-actions` and `gradle` updates weekly with a 7-day cooldown; `.github/CODEOWNERS` assigns `* @wolffaxn`.

## Repository Structure

- `flake.nix` – Nix flake defining `packages.{default,kotlin-nix-template}`, `apps.{default,update-deps}`, and `devShells.default`.
- `deps.json` – Nix `mitm-cache` lockfile for reproducible offline Gradle builds.
- `settings.gradle.kts` – Gradle root settings (`rootProject.name = "kotlin-nix-template"`, includes `:app`, `foojay-resolver-convention` `0.8.0`).
- `gradle/libs.versions.toml` – Centralized dependency and plugin versions (Kotlin JVM, Guava, JUnit Jupiter).
- `gradle/wrapper/`, `gradlew`, `gradlew.bat` – Gradle 8.8 wrapper.
- `app/build.gradle.kts` – `:app` module configuration (Kotlin JVM, `application`, Java 21 toolchain, JUnit 5).
- `app/src/main/kotlin/org/example/App.kt` – Application entry point (`org.example.AppKt`).
- `app/src/test/kotlin/org/example/AppTest.kt` – JUnit 5 unit tests (`kotlin.test`).
- `.envrc` – `direnv` configuration loading `use flake` when `nix` is installed.
- `.github/workflows/ci.yml` – GitHub Actions CI workflow (Gradle verification + Nix flake check/build).
- `.github/dependabot.yml` – Weekly Dependabot updates for `github-actions` and `gradle` with a 7-day cooldown.
- `.gitattributes`, `.gitignore`, `.github/CODEOWNERS` – Line-ending rules, ignored outputs, and repository ownership.

## Build, Run & Verification Commands

### Nix

```bash
# Generate or refresh Gradle dependency hashes in deps.json (requires network)
nix run .#update-deps -- ./deps.json

# Build the package (:app:installDist) and run unit tests (:app:test) offline
nix build

# Run the built executable
./result/bin/kotlin-nix-template
nix run

# Validate flake outputs and checks
nix flake check

# Enter the development shell (jdk21_headless, gradle_8, JAVA_HOME)
nix develop
```

### Gradle Wrapper

```bash
./gradlew :app:test         # Run JUnit 5 unit tests
./gradlew :app:run          # Run the application
./gradlew :app:installDist  # Assemble distribution under app/build/install/app/
./gradlew check             # Run all Gradle verification tasks
```

## Conventions & Important Details

- **Offline Nix builds & `deps.json`:** Whenever dependencies or plugins change in `gradle/libs.versions.toml`, `settings.gradle.kts`, or `app/build.gradle.kts`, regenerate `deps.json` with `nix run .#update-deps -- ./deps.json` before running `nix build`.
- **Git visibility for Flakes:** Nix Flakes only see Git-tracked (or staged) files. Stage new files (`flake.nix`, `deps.json`, new Kotlin sources) before evaluating or building with Nix.
- **JDK & Gradle version alignment:** `app/build.gradle.kts` pins Java 21 and `gradle/libs.versions.toml` pins Kotlin `1.9.22` (requires Gradle 8). `flake.nix` pins `pkgs.jdk21_headless` and `pkgs.gradle_8` with `javaToolchains = [ jdk ]` and `-Porg.gradle.java.installations.auto-download=false` so `foojay-resolver` never attempts to download a JDK inside the Nix sandbox. Keep these versions synchronized when upgrading.
- **Coupled rename points:** Renaming the root project or `:app` module requires updating `settings.gradle.kts` together with `pname`, `gradleBuildTask`, `gradleCheckTask`, and `app/build/install/app/` paths in `flake.nix`.
- **Line endings & ignored artifacts:** Keep LF on `gradlew` and CRLF on `*.bat` (see `.gitattributes`). Never commit `.direnv`, `.gradle`, `build`, or `result`.
- **Commits:** Prefer concise English Conventional Commits (e.g., `feat(github): add owners`).

## Agent Guidelines

- Keep changes minimal, idiomatic, and suitable for a starter template.
- After editing Kotlin or Gradle files, verify with `./gradlew check` (and `nix build` / `nix flake check` when Nix is available; update `deps.json` if dependencies changed).
- Keep `AGENTS.md` synchronized whenever repository structure, tool versions, or build/verification commands change.
