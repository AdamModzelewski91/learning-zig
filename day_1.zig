const std = @import("std");
const mem = std.mem;

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();

    const text = @embedFile("input.txt");

    // try partOne(text);
    try partTwo(text);
}

fn partOne(text: []const u8) !void {
    var iter = mem.tokenizeScalar(u8, text, '\n');
    var marker: i32 = 50;
    var count: i32 = 0;

    while (iter.next()) |item| {
        const side = item[0];
        const num = try std.fmt.parseInt(i32, item[1..], 10);
        _ = switch (side) {
            'R' => {
                marker = @mod(marker + num, 100);
                if (marker == 0) count += 1;
            },
            'L' => {
                const val = if (marker < num) @mod(marker + 1000 - num, 100) else marker - num;
                if (val == 0) count += 1;
                marker = val;
            },
            else => unreachable,
        };
        std.debug.print("count: {} marker: {}\n", .{ count, marker });
    }

    std.debug.print("end {} {}", .{ count, marker });
}

fn partTwo(text: []const u8) !void {
    var iter = mem.tokenizeScalar(u8, text, '\n');
    var marker: i32 = 50;
    var count: i32 = 0;

    while (iter.next()) |item| {
        const side = item[0];
        const rotation = try std.fmt.parseInt(i32, item[1..], 10);

        _ = switch (side) {
            'R' => {
                marker = @mod(marker + rotation, 100);

                if (marker < rotation and rotation <= 100) {
                    count += 1;
                } else if (rotation > 100) {
                    count += @divTrunc(marker + rotation, 100);
                }

                std.debug.print("side: {} marker: {} rotation: {} count: {}\n", .{ side, marker, rotation, count });
            },
            'L' => {
                const val = if (marker < rotation) @mod(marker + 1000 - rotation, 100) else marker - rotation;

                if (marker <= rotation and rotation <= 100) {
                    count += 1;
                } else if (rotation > 100) {
                    count += @divTrunc(@as(i32, @intCast(@abs(marker + 1000 - rotation))), 100);
                }
                marker = val;

                std.debug.print("side: {} marker: {} rotation: {} count: {} \n", .{ side, marker, rotation, count });
            },
            else => unreachable,
        };
        // std.debug.print("count: {} marker: {}\n", .{ count, marker });
    }
    std.debug.print("end {} count: {}", .{ marker, count });
}
