# Removed Features

**Version:** 1.0.0  
**Last Updated:** 2026-01-11  
**Project:** ghostty-m2 (macOS arm64 only)

---

## Overview

This document tracks features and platform support that have been intentionally removed from ghostty-m2 as part of the platform slimming process. ghostty-m2 targets macOS arm64 (Apple Silicon) exclusively.

---

## Platform Support Removed

| Platform | Status | Wave | Notes |
|----------|--------|------|-------|
| Linux (all variants) | Removed | Wave 1 | Target lock in build.zig |
| Windows | Removed | Wave 1 | Target lock in build.zig |
| FreeBSD | Removed | Wave 1 | Target lock in build.zig |
| x86_64 macOS | Removed | Wave 1 | arm64 only |

---

## Backend Removals

| Component | Original | Kept | Removed | Wave |
|-----------|----------|------|---------|------|
| **Renderer** | OpenGL, Metal | Metal | OpenGL | Planned |
| **Font Backend** | FreeType, CoreText | CoreText, HarfBuzz | FreeType | Planned |
| **App Runtime** | GTK, macOS Native | macOS Native | GTK | Wave 1 |

---

## Feature Removals

| Feature | Reason | Wave | Impact |
|---------|--------|------|--------|
| GTK Runtime | Linux-only | Wave 1 | No Linux builds |
| X11 Support | Linux-only | Wave 1 | No X11 |
| Wayland Support | Linux-only | Wave 1 | No Wayland |
| Flatpak Packaging | Linux-only | Wave 1 | No Flatpak |
| Snap Packaging | Linux-only | Wave 1 | No Snap |

---

## Directory Removals

| Directory | Contents | Status | Wave |
|-----------|----------|--------|------|
| `src/apprt/gtk/` | GTK runtime code | Removed | Wave 1 |
| `flatpak/` | Flatpak build configs | Planned removal | - |
| `snap/` | Snap build configs | Planned removal | - |
| `dist/linux/` | Linux distribution files | Planned removal | - |
| `dist/windows/` | Windows distribution files | Planned removal | - |

---

## Never-Touch Zones (Preserved)

The following areas are explicitly preserved and must NOT be modified:

- `src/terminal/` - VT state machine (core functionality)
- `src/termio/` - PTY/IO handling (core functionality)
- `src/unicode/` - Unicode processing (core functionality)
- `src/input/` - Input handling (core functionality)
- `src/simd/` - SIMD optimizations (quarantine only)

---

## Adding Entries

When removing a feature, add an entry with:
1. **Feature/Component name**
2. **Reason for removal**
3. **Wave in which it was removed**
4. **Impact of removal**

---

## Changelog

### Wave 1 (2026-01-11)
- Initial document creation
- Target lock: aarch64-macos only
- GTK runtime marked for removal

---

*Maintained by Teams Alpha, Beta, and Gamma*

