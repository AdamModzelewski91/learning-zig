const std = @import("std");
const mem = std.mem;
const heap = std.heap;
const log = std.log;

pub fn Stack(comptime T:type)  type {
    return struct {
        allocator: mem.Allocator,
        items: []T = &.{},
        cap: usize = 0,

        const growth_factor = 2;
        const Self = @This();

        pub fn freeAndReset(self: *Self) void {
            if (self.cap == 0) return;
            self.allocator.free(self.items.ptr[0..self.cap]);
            self.items = &.{};
            self.cap = 0;
        }

        pub fn push(self: *Self, item: T) !void {
            if (self.items.len + 1 > self.cap) try self.grow();
            self.items.ptr[self.items.len] = item;
            self.items.len += 1;
        }

        fn pop(self: *Self) ?T {
            if (self.items.len == 0) return null;
            self.items.len -= 1;
            return self.items.ptr[self.items.len];
        }


        fn grow(self: *Self) !void {
            const old_len = self.items.len;
            const new_cap =  if (self.cap == 0) 8 else self.cap * growth_factor;
            self.items = try self.allocator.realloc(self.items.ptr[0 ..self.cap], new_cap);
            log.debug("Grew {} -> {}", .{self.cap, new_cap});
            self.cap = new_cap;
            self.items.len = old_len;
        }
    };
}

pub fn main() !void {
    var gpa = heap.GeneralPurposeAllocator(.{}){};
    defer _= gpa.deinit();
    const allocator = gpa.allocator();

    var stack = Stack(f32){.allocator =  allocator};
    defer stack.freeAndReset();

    for (0..10) |i| {
        try stack.push(@floatFromInt(i));

        std.debug.print("Stack{s} ", .{"{"});
        for (stack.items, 0..) |item, j| {
            if (j != 0) std.debug.print(", ",.{});
            std.debug.print("{x}",.{item});
        }
        std.debug.print(" {s}\n", .{"}"});
    }

    while (stack.pop()) |item2|{
        std.debug.print("{}\n", .{item2});

        std.debug.print("Stack{s} ", .{"{"});
        for (stack.items, 0..) |item, j| {
            if (j != 0) std.debug.print(", ",.{});
            std.debug.print("{x}",.{item});
        }
        std.debug.print(" {s}\n", .{"}"});
    }

    stack.freeAndReset();

    for (0..20) |i| {
        try stack.push(@floatFromInt(i));

        std.debug.print("Stack{s} ", .{"{"});
        for (stack.items, 0..) |item, j| {
            if (j != 0) std.debug.print(", ",.{});
            std.debug.print("{x}",.{item});
        }
        std.debug.print(" {s}\n", .{"}"});
    }
}