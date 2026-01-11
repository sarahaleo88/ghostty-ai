const std = @import("std");

/// Runtime is the runtime to use for Ghostty. All runtimes do not provide
/// equivalent feature sets.
pub const Runtime = enum {
    /// Will not produce an executable at all when `zig build` is called.
    /// This is only useful if you're only interested in the lib only (macOS).
    none,

    // Removed: GTK4 (Linux only)
    // gtk,

    pub fn default(target: std.Target) Runtime {
        _ = target;
        // macOS only: always use none (libghostty built by Xcode)
        return .none;
    }
};

test {
    _ = Runtime;
}

