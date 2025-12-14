const std = @import("std");
const Allocator = std.mem.Allocator;
const Reader = std.Io.Reader;
const Writer = std.Io.Writer;

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer = std.fs.File.stdout().writer(&stdout_buffer);
    const stdout = &stdout_writer.interface;

    var stderr_buffer: [1024]u8 = undefined;
    var stderr_writer = std.fs.File.stderr().writer(&stderr_buffer);
    const stderr = &stderr_writer.interface;

    var stdin_buffer: [1024]u8 = undefined;
    var stdin_reader = std.fs.File.stdin().reader(&stdin_buffer);
    const stdin = &stdin_reader.interface;

    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    switch (args.len) {
        1 => try runPrompt(stdin, stdout),
        2 => {
            const bytes = try readFile(args[1], allocator);
            defer allocator.free(bytes);
            run(bytes);
        },
        else => {
            try stderr.print("Usage: zlox [script]\n", .{});
            try stderr.flush();
            std.process.exit(64);
        },
    }
}

fn readFile(path: []const u8, alloc: Allocator) ![]u8 {
    var file = try std.fs.cwd().openFile(path, .{});
    defer file.close();

    const stats = try file.stat();

    const bytes = try std.fs.Dir.readFileAlloc(std.fs.cwd(), alloc, path, stats.size);
    return bytes;
}

fn runPrompt(reader: *Reader, writer: *Writer) !void {
    while (true) {
        try writer.print(">> ", .{});
        try writer.flush();
        const input = try reader.takeDelimiterExclusive('\n');
        run(input);
    }
}

fn run(source: []const u8) void {
    std.debug.print("{s}\n", .{source});
}
