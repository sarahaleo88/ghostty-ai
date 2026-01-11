# Agent Development Guide

A file for guiding coding agents (https://agents.md/).

## Scope and Principles

- Follow CONTRIBUTING.md: disclose AI assistance in any PR description.
- AI assistance is for code only; do not generate media assets.
- Prefer minimal, targeted changes over refactors.
- Do not use destructive git commands unless explicitly requested.
- Match existing patterns and file-local naming conventions.

## Commands (Common)

- Build (debug): `zig build`
- Run app: `zig build run`
- Unit tests (Zig): `zig build test`
- Unit tests filter: `zig build test -Dtest-filter=<test name>`
- Format Zig: `zig fmt .`
- Format non-Zig (docs/resources): `prettier -w .`

## Commands (Single Test Focus)

- Zig unit test filter: `zig build test -Dtest-filter=<test name>`
- libghostty-vt test filter: `zig build test-lib-vt -Dtest-filter=<test name>`
- Acceptance test (single case): from `test/` run
  `./run-host.sh --exec <terminal> --case /src/cases/<path>.sh`
- Nix VM test (single): `nix run .#check.<system>.<test-name>.driver`

## Commands (Build Variants)

- Release-fast build: `zig build -Doptimize=ReleaseFast`
- Source tarball: `zig build dist`
- Source tarball validation: `zig build distcheck`
- Update translations: `zig build update-translations`
- Valgrind run (Linux): `zig build run-valgrind`

## Commands (Lint/Format)

- Prettier (docs/resources): `prettier -w .`
- Prettier via Nix: `nix develop -c prettier --write .`
- Alejandra (Nix): `alejandra .` or `nix develop -c alejandra .`
- Typos (CI): `typos` (via `nix develop -c typos` in CI)
- Shellcheck (CI): `shellcheck <files>`

## Directory Structure

- Shared Zig core: `src/`
- C API: `include/`
- macOS app: `macos/`
- GTK app: `src/apprt/gtk/`
- Acceptance tests: `test/`
- Examples: `example/`
- Nix infra: `nix/`

## macOS App

- Do not use `xcodebuild` directly.
- Build with `zig build` and run with `zig build run`.
- Xcode SDK must be installed; main branch expects Xcode 26 + macOS 26 SDK.

## libghostty-vt

- Build: `zig build lib-vt`
- Build Wasm: `zig build lib-vt -Dtarget=wasm32-freestanding`
- Test: `zig build test-lib-vt`
- Test filter: `zig build test-lib-vt -Dtest-filter=<test name>`
- When working on libghostty-vt, do not build the full app.
- For C-only changes, skip Zig tests and build all examples.

## Acceptance Tests

- Run a single test from `test/` with `run-host.sh`.
- The test suite expects `ghostty` binary in the `test/` directory.
- Use `--update` to refresh screenshots, and git to revert if needed.

## Code Style (General)

- Use `zig fmt .` as the single source of Zig formatting truth.
- Use Prettier for docs/resources; keep versions aligned with `nix/devShell.nix`.
- Keep changes minimal; avoid unrelated formatting churn.
- Prefer explicit over clever; readability is a primary goal.

## Code Style (Imports)

- Order imports at top of file:
  1) `std` and core aliases
  2) `builtin`
  3) third-party packages
  4) local project modules
- Use `_ = @import("file.zig");` for side-effect-only imports in tests.

## Code Style (Naming)

- Types: PascalCase (e.g., `App`, `Termio`, `Ghostty`).
- Functions: camelCase (e.g., `sizeReport`, `setModifyKeyFormat`).
- Variables/fields: snake_case for locals and fields (match surrounding file).
- Constants: snake_case unless they represent a type-like symbol.
- Follow the existing file's naming conventions when in doubt.

## Code Style (Visibility and Layout)

- Use `pub` only for API surface; default to private.
- Group related declarations; keep top-level constants near imports.
- Use `//!` for module docs and `///` for public API docs.
- Avoid large blocks of commented-out code.

## Code Style (Error Handling)

- Prefer `try` for propagation; avoid swallowing errors.
- Define module-specific error sets when appropriate.
- Use `catch unreachable` only when truly impossible by construction.
- Use `defer` for cleanup; pair resource acquisition with release.
- When logging errors, include the error value in the message.

## Code Style (Logging)

- Use `std.log` or the project logger patterns in `src/main_ghostty.zig`.
- Avoid expensive debug logs in release paths unless gated.

## Code Style (Zig Tests)

- Use `test { ... }` blocks with clear scoping.
- Prefer narrow, deterministic tests; use `-Dtest-filter` for isolation.

## Swift and Shell Conventions

- Swift: 4-space indent, trim trailing whitespace (see `.editorconfig`).
- Shell: 2-space indent (see `.editorconfig`).

## Documentation and Translations

- Documentation is formatted with Prettier.
- Translation guidance: see `po/README_TRANSLATORS.md` and `po/README_CONTRIBUTORS.md`.

## CI Notes (Reference)

- CI runs `zig fmt`, `prettier`, `alejandra`, `typos`, and `shellcheck`.
- CI builds and tests across macOS, Linux, Windows, and Nix targets.

## Cursor/Copilot Rules

- No `.cursor/rules/`, `.cursorrules`, or `.github/copilot-instructions.md` found.
