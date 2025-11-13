pub fn main() !void {
    var gpa_: std.heap.DebugAllocator(.{}) = .init;
    defer std.debug.assert(gpa_.deinit() == .ok);
    const gpa = gpa_.allocator();

    var child = std.process.Child.init(&.{"zig-out/bin/poll-test-app"}, gpa);
    child.stderr_behavior = .Pipe;

    var writer_buf: [1024]u8 = undefined;
    var reader_buf: [1024]u8 = undefined;

    var writer = std.fs.File.stdout().writer(&writer_buf);

    try child.spawn();
    log.info("child spawned with ID {d}", .{try getProcessId(&child)});

    var poller = std.Io.poll(gpa, enum { stderr }, .{ .stderr = child.stderr.? });
    defer poller.deinit();

    var reader = child.stderr.?.reader(&reader_buf);

    while (try poller.pollTimeout(50 * std.time.ns_per_ms)) {
        _ = try reader.interface.stream(&writer.interface, .unlimited);
        try writer.interface.flush();
    }

    const term = try child.wait();
    log.info("child exited with code {d}", .{term.Exited});
}

extern fn GetProcessId(handle: std.os.windows.HANDLE) std.os.windows.DWORD;
fn getProcessId(proc: *const std.process.Child) !u32 {
    return switch (builtin.os.tag) {
        .linux => if (proc.id < 0) error.InvalidId else @intCast(proc.id),
        .windows => GetProcessId(proc.id),
        else => @compileError("Not implemented"),
    };
}

const builtin = @import("builtin");
const std = @import("std");
const log = std.log.scoped(.listener);
