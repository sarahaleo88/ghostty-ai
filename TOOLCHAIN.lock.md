# Toolchain Lock

| Tool | Version | Source |
|------|---------|--------|
| Zig | 0.15.2 | ziglang.org |
| Xcode | 26.2+ | App Store |
| macOS SDK | 26.2+ | Xcode |
| LLVM | (Zig bundled) | - |

## Target Platform

| Attribute | Value |
|-----------|-------|
| OS | macOS 14+ (Sonoma) |
| Architecture | arm64 (Apple Silicon) |
| GPU Backend | Metal only |
| Font Backend | CoreText (HarfBuzz retained) |

## Verification Commands

```bash
zig version    # Should output 0.15.2
xcodebuild -version
xcrun --show-sdk-version
uname -m       # Should output arm64
```

## Notes

- This toolchain lock is specific to ghostty-m2
- All builds must target aarch64-macos only
- Cross-compilation to other platforms is not supported

