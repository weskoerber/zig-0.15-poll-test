pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const app = b.addExecutable(.{
        .name = "poll-test-app",
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .root_source_file = b.path("src/app/main.zig"),
        }),
    });
    b.installArtifact(app);

    const listener = b.addExecutable(.{
        .name = "poll-test-listener",
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .root_source_file = b.path("src/listener/main.zig"),
        }),
    });
    b.installArtifact(listener);
    listener.step.dependOn(&app.step);

    const run_exe = b.addRunArtifact(listener);
    if (b.args) |args| {
        run_exe.addArgs(args);
    }

    const run_step = b.step("run", "Run the program");
    run_step.dependOn(&run_exe.step);
}

const std = @import("std");
