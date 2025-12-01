const std = @import("std");

pub const Runner = struct {
    extension: [] const u8,
    pretty: []const u8,
    runn: *const fn ([]const u8, std.mem.Allocator) ?std.process.Child
};

// for gitignore
pub fn makeExeName(path: []const u8, allocator: std.mem.Allocator) ![]u8 {
    const short_name = path[0..std.mem.lastIndexOf(u8, path, ".") orelse path.len];
    return std.mem.concat(allocator, u8, &.{short_name, ".runnable"});
}

pub fn runC(path: []const u8, allocator: std.mem.Allocator) ?std.process.Child {
    _ = path;
    _ = allocator;

    return null;
}

pub fn runCpp(path: []const u8, allocator: std.mem.Allocator) ?std.process.Child{
    const parsed_name = makeExeName(path, allocator) catch return null;

    var gpp = std.process.Child.init(&.{"g++" , "-O3", path, "-o", parsed_name}, allocator);
    _ = gpp.spawnAndWait() catch return null;

    return std.process.Child.init(&.{parsed_name}, allocator);
}

pub fn runRust(path: []const u8, allocator: std.mem.Allocator) ?std.process.Child{
    const parsed_name = makeExeName(path, allocator) catch return null;

    var rustc = std.process.Child.init(&.{"rustc" , "-O", path, "-o", parsed_name}, allocator);
    _ = rustc.spawnAndWait() catch return null;

    return std.process.Child.init(&.{parsed_name}, allocator);
}

pub fn runZig(path: []const u8, allocator: std.mem.Allocator) ?std.process.Child{
    return std.process.Child.init(&.{"zig", "run", path, "-Doptimize=ReleaseFast", "-O", "ReleaseFast"}, allocator);
}

pub fn runGo(path: []const u8, allocator: std.mem.Allocator) ?std.process.Child{
    return std.process.Child.init(&.{"go", "run", path}, allocator);
}

pub fn runPython(path: []const u8, allocator: std.mem.Allocator) ?std.process.Child{
    return std.process.Child.init(&.{"python" , path}, allocator);
}

pub fn runBun(path: []const u8, allocator: std.mem.Allocator) ?std.process.Child{
    return std.process.Child.init(&.{"bun" , path}, allocator);
}

pub fn runNode(path: []const u8, allocator: std.mem.Allocator) ?std.process.Child{
    return std.process.Child.init(&.{"node" , path}, allocator);
}
