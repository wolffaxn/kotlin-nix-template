# kotlin-nix-template

[![Built with Nix](https://img.shields.io/static/v1?logo=nixos&logoColor=white&label=&message=Built%20with%20Nix&color=5277c3)](https://builtwithnix.org)
[![NixOS Unstable](https://img.shields.io/badge/NixOS-unstable-blue.svg?style=flat-square&logo=NixOS&logoColor=white)](https://nixos.org)
[![MIT licensed](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![GitHub last commit (branch)](https://img.shields.io/github/last-commit/wolffaxn/kotlin-nix-template/main.svg)](https://github.com/wolffaxn/kotlin-nix-template)

Build Kotlin projects with Nix.

## Usage

### Generate or update Gradle dependency lockfile (`deps.json`)

Gradle dependencies are locked via nixpkgs' `gradle.fetchDeps` (`mitm-cache`) so Nix builds remain reproducible and offline. Run this whenever dependencies in `gradle/libs.versions.toml` or `*.gradle.kts` change:

```bash
nix run .#update-deps -- ./deps.json
```

### Build and run

```bash
nix build
./result/bin/kotlin-nix-template

# Or run directly:
nix run
```

### Development shell

```bash
nix develop
```

If you use `direnv`, the included `.envrc` loads the flake automatically.

# License

This project is licensed under the terms of the [MIT license](LICENSE).
