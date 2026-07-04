const std = @import("std");

pub fn build_project(b: *std.Build) void {

    const target = b.resolveTargetQuery(.{
        .cpu_arch = .xtensa,
        .cpu_model = .{ .explicit = &std.Target.xtensa.cpu.esp32 },
        .os_tag = .freestanding,
        .abi = .none,
    });

    const optimize = b.standardOptimizeOption(.{});

    const main_module = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
        .strip = true,
    });

    const elf = b.addExecutable(.{
        .name = "firmware.elf",
        .root_module = main_module,
    });

    b.installArtifact(elf);
}

pub const build = build_project;
