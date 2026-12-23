const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const test_filter = b.option([]const u8, "test-filter", "Run only tests whose name contains this string") orelse "";

    const exe = b.addExecutable(.{
        .name = "z-weather-cli",
        .root_source_file = .{ .path = "src/main.zig" },
        .target = target,
        .optimize = optimize,
    });

    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(exe.step);
    if (b.args) |args| {
        run_cmd.addArgs(args);
    }
    const run_step = b.step("run", "Run the app");
    run_step.dependOn(&run_cmd.step);

    const unit_tests = b.addTest(.{
        .root_source_file = .{ .path = "src/main.zig" },
        .target = target,
        .optimize = optimize,
        .filters = if (test_filter.len > 0) &.{test_filter} else &.{},
    });
    const run_unit_tests = b.addRunArtifact(unit_tests);

    const weather_tests = b.addTest(.{
        .root_source_file = .{ .path = "src/weather.zig" },
        .target = target,
        .optimize = optimize,
        .filters = if (test_filter.len > 0) &.{test_filter} else &.{},
    });
    const run_weather_tests = b.addRunArtifact(weather_tests);

    const weather_helper_tests = b.addTest(.{
        .root_source_file = .{ .path = "src/weather_test.zig" },
        .target = target,
        .optimize = optimize,
        .filters = if (test_filter.len > 0) &.{test_filter} else &.{},
    });
    const run_weather_helper_tests = b.addRunArtifact(weather_helper_tests);

    const pressure_tests = b.addTest(.{
        .root_source_file = .{ .path = "src/pressure.zig" },
        .target = target,
        .optimize = optimize,
        .filters = if (test_filter.len > 0) &.{test_filter} else &.{},
    });
    const run_pressure_tests = b.addRunArtifact(pressure_tests);

    const indices_tests = b.addTest(.{
        .root_source_file = .{ .path = "src/indices.zig" },
        .target = target,
        .optimize = optimize,
        .filters = if (test_filter.len > 0) &.{test_filter} else &.{},
    });
    const run_indices_tests = b.addRunArtifact(indices_tests);

    const indices_helper_tests = b.addTest(.{
        .root_source_file = .{ .path = "src/indices_test.zig" },
        .target = target,
        .optimize = optimize,
        .filters = if (test_filter.len > 0) &.{test_filter} else &.{},
    });
    const run_indices_helper_tests = b.addRunArtifact(indices_helper_tests);

    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_unit_tests.step);
    test_step.dependOn(&run_weather_tests.step);
    test_step.dependOn(&run_weather_helper_tests.step);
    test_step.dependOn(&run_pressure_tests.step);
    test_step.dependOn(&run_indices_tests.step);
    test_step.dependOn(&run_indices_helper_tests.step);

    const check_step = b.step("check", "Check that the project compiles");
    check_step.dependOn(&exe.step);
    check_step.dependOn(&unit_tests.step);
    check_step.dependOn(&weather_tests.step);
    check_step.dependOn(&weather_helper_tests.step);
    check_step.dependOn(&pressure_tests.step);
    check_step.dependOn(&indices_tests.step);
    check_step.dependOn(&indices_helper_tests.step);

    const fmt = b.addFmt(.{ .paths = &.{ "build.zig", "src" } });
    const fmt_step = b.step("fmt", "Format source files");
    fmt_step.dependOn(&fmt.step);

    const fmt_check = b.addFmt(.{ .paths = &.{ "build.zig", "src" }, .check = true });
    const fmt_check_step = b.step("fmt-check", "Check source formatting");
    fmt_check_step.dependOn(&fmt_check.step);

    const ci_step = b.step("ci", "Run compilation checks, tests, and formatting checks");
    ci_step.dependOn(check_step);
    ci_step.dependOn(test_step);
    ci_step.dependOn(fmt_check_step);

    const clean_step = b.step("clean", "Remove build artifacts");
    const remove_zig_out = b.addRemoveDirTree(b.path("zig-out"));
    clean_step.dependOn(&remove_zig_out.step);
    const remove_zig_cache = b.addRemoveDirTree(b.path(".zig-cache"));
    clean_step.dependOn(&remove_zig_cache.step);

    // Optimized release builds
    const release_fast = b.addExecutable(.{
        .name = "z-weather-cli",
        .root_source_file = .{ .path = "src/main.zig" },
        .target = target,
        .optimize = .ReleaseFast,
    });
    const install_release_fast = b.addInstallArtifact(release_fast, .{});
    const release_step = b.step("release", "Build an optimized (ReleaseFast) binary");
    release_step.dependOn(&install_release_fast.step);

    const release_small = b.addExecutable(.{
        .name = "z-weather-cli",
        .root_source_file = .{ .path = "src/main.zig" },
        .target = target,
        .optimize = .ReleaseSmall,
    });
    const install_release_small = b.addInstallArtifact(release_small, .{});
    const release_small_step = b.step("release-small", "Build a size-optimized (ReleaseSmall) binary");
    release_small_step.dependOn(&install_release_small.step);
}
