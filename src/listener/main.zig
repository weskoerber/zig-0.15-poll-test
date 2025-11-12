pub fn main() !void {
    var gpa_: std.heap.DebugAllocator(.{}) = .init;
    defer std.debug.assert(gpa_.deinit() == .ok);
    const gpa = gpa_.allocator();

    var child = std.process.Child.init(&.{"zig-out/bin/poll-test-app"}, gpa);
    child.stderr_behavior = .Pipe;

    var writer_buf: [4096]u8 = undefined;
    var reader_buf: [4096]u8 = undefined;

    var writer = std.fs.File.stdout().writer(&writer_buf);

    try child.spawn();
    log.info("child spawned with ID {d}", .{child.id});

    var poller = std.Io.poll(gpa, enum { stderr }, .{ .stderr = child.stderr.? });
    defer poller.deinit();

    var reader = child.stderr.?.reader(&reader_buf);

    while (try poller.pollTimeout(50 * std.time.ns_per_ms)) {
        _ = try reader.interface.streamRemaining(&writer.interface);
        try writer.interface.flush();
    }

    const term = try child.wait();
    log.info("child exited with code {d}", .{term.Exited});
}

const std = @import("std");
const log = std.log.scoped(.listener);
