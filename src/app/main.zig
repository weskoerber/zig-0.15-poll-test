pub fn main() !void {
    for (0..8) |i| {
        std.Thread.sleep(250 * std.time.ns_per_ms);
        log.info("[{d}]: Hello, world!", .{i});
    }
}

const std = @import("std");
const log = std.log.scoped(.app);
