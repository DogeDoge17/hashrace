const std = @import("std");
const runner = @import("runner.zig");

const runners = [_]runner.Runner {
    .{ .pretty = "C++", .extension = ".cpp", .runn = &runner.runCpp },
    .{ .pretty = "Rust", .extension = ".rs", .runn = &runner.runRust },
    .{ .pretty = "Zig", .extension = ".zig", .runn = &runner.runZig },
    .{ .pretty = "Go", .extension = ".go", .runn = &runner.runGo },
    .{ .pretty = "Python", .extension = ".py", .runn = &runner.runPython },
    .{ .pretty = "C", .extension = ".c", .runn = &runner.runC },
    .{ .pretty = "Bun", .extension = ".ts", .runn = &runner.runBun },
    .{ .pretty = "Node", .extension = ".js", .runn = &runner.runNode },
};

// std.fmt.parrseint isnt enough 😾
pub fn parse(buffer: []const u8) ?i64 { 
    var result:i64 = 0;
    var found_number = false;

    var i: usize = 0;
    while (i < buffer.len) : (i += 1) {
        const char = buffer[i];

        if (char == 0x1B) {
            i += 1;
            while (i < buffer.len and buffer[i] != 'm') : (i += 1) {}
            continue;
        }

        const is_number = char >= '0' and char <= '9';
        if(!found_number ) { 
            if(is_number) { found_number = true; } 
            else continue;
        }
        else if(found_number and !is_number) break;

        result *= 10;
        result += char - '0';
    }

    return result;
}

pub fn run(path: []const u8, runnerInfo: runner.Runner, allocator: std.mem.Allocator) ?i64 {
    var process = runnerInfo.runn(path, allocator) orelse return null;
    process.stdout_behavior = .Pipe;
    _ = process.spawn() catch return null;
    
    const stdout = process.stdout.?.readToEndAlloc(allocator, 5000) catch return null;
    
    return parse(stdout);
}

pub fn scan(path: []const u8, allocator: std.mem.Allocator) !void {
    var dir = try std.fs.cwd().openDir(path, .{ .iterate = true, .access_sub_paths = true });
    var iter = dir.iterate();

    fileIter:
    while(try iter.next()) |file| {
        const extendedPath = try std.mem.concat(allocator, u8, &.{path, &.{std.fs.path.sep}, file.name});
        defer allocator.free(extendedPath);

        if(file.kind == .directory) {
            try scan(extendedPath, allocator);
        }
        
        for(runners) |runnerInfo| {
            if (std.mem.endsWith(u8, file.name, runnerInfo.extension)) {
                const foo = run(extendedPath, runnerInfo, allocator) orelse continue :fileIter;

                std.debug.print("{s}: {}\n", .{file.name, foo});
                break;
            }
        }
    }
}


pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();

    try scan("contenders", arena.allocator());
}
