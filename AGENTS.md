# AGENTS.md

## Directory Structure

- Store custom profiles for files such as `.zshrc` and `.emacs` in `./rc.d`. Filenames in this directory must not start with a dot.
- Store scripts and binaries needed to load profiles in `./bin`.
- Store scripts that run only once per profile, such as installation scripts, in `./scripts`.

## Conventions

- Preserve file extensions such as `.zsh` and `.el`.
- Add comments to explain complex logic or expressions that are hard to read because they contain many special characters on a single line.
- Split large profiles and recipes into smaller units.
  - If a profile exceeds 300 lines, split it into an entry point and separate handler files.
  - If a recipe in `justfile` exceeds 80 lines, move its logic into a script in `./scripts` and call the script from `justfile`.

## Dependencies

- In `justfile`, keep the check and installation steps for each dependency in the same recipe. Use separate recipes for different dependencies, such as Zsh and Oh My Zsh.
- When introducing an external dependency, ask the user how to classify it.
  - **Required** — Fail with an error if the dependency is missing.
  - **Auto-installable** — Run an installation script if the dependency is missing.
  - **Optional** — If the dependency is missing, skip only the features that use it.
- Check required and auto-installable dependencies in `justfile`. Use them directly in profiles without repeating those checks. At load time, profiles should check only for optional dependencies.
