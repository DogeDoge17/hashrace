const std = @import("std");

var map:std.StringHashMapUnmanaged(u64) = undefined;

const words = [_][]const u8{
  "hi",
  "salute",
  "hola",
  "free mario",
  "GO KEN GOOOOOOOOOOOOOOO",
  "neva eva will i change on my fellas",
};

var iterations:u64 = 0;
var trash:u64 = 0;

var started: bool = false;

fn runnn() void {
    var key: usize = 0;

    @atomicStore(bool, &started, true, .monotonic); 

    while(true) {
        key = (key +% 1) % words.len;

        trash = trash +% (map.get(words[key]) orelse continue);

        iterations = iterations +% 1;
    }
}

pub fn main() !void {

    map = .empty;
    for(words, 0..)  |word, i| {
        try map.put(std.heap.page_allocator,  word, @as(u64, @intCast(i)));
    }

    var thread = try std.Thread.spawn(.{ .allocator = std.heap.page_allocator }, runnn, .{});
    thread.detach();

    while(!@atomicLoad(bool, &started,.monotonic)) {}

    std.Thread.sleep(1000000000);

    const results = iterations;

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer = std.fs.File.stdout().writer(&stdout_buffer);
    const stdout = &stdout_writer.interface;

    try stdout.print("{}\n", .{results});

    try stdout.flush(); 
}
