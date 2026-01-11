const std = @import("std");
const WasmTarget = @import("../os/wasm/target.zig").Target;

/// Possible implementations, used for build options.
/// NOTE: OpenGL and WebGL have been removed (macOS Metal only)
pub const Backend = enum {
    // opengl,  // Removed: Linux only
    metal,
    // webgl,  // Removed: WASM only

    pub fn default(
        target: std.Target,
        wasm_target: WasmTarget,
    ) Backend {
        _ = wasm_target;
        // macOS only: always use Metal
        if (target.os.tag.isDarwin()) return .metal;
        // Non-Darwin targets are not supported
        return .metal;
    }
};
