const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());

    if (args.len < 2) {
        std.debug.print("Usage: {s} <file>\n", .{args[0]});
        return;
    }

    const file_path = args[1];
    const io = init.io;

    // Memory Limits
    const tape_max_index = 30000;
    var work_tape_index: u32 = 0;

    // stdout for printing user messages
    var stdout_buffer: [2048]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    // stdin for taking user input
    var stdin_buffer: [2048]u8 = undefined;
    var stdin_writer = std.Io.File.stdin().reader(io, &stdin_buffer);
    const stdin = &stdin_writer.interface;

    // Initialize Buffers/tape
    var read_tape: [30000]u8 = undefined; // Limiting the user code to be 30000 characters
    var work_tape: [30000]u8 = [_]u8{0} ** 30000;

    const contents = std.Io.Dir.readFile(std.Io.Dir.cwd(), io, file_path, &read_tape) catch |err| switch (err) {
        error.FileNotFound => {
            try stdout.print("File not found\n", .{});
            try stdout.flush();
            return;
        },
        error.AccessDenied => {
            try stdout.print("Access denied\n", .{});
            try stdout.flush();
            return;
        },
        error.SystemResources => {
            try stdout.print("Out of memory\n", .{});
            try stdout.flush();
            return;
        },
        else => {
            try stdout.print("Error reading file: {s}\n", .{@errorName(err)});
            try stdout.flush();
            return;
        },
    };

    if (contents.len == 0) {
        try stdout.print("Empty File\n", .{});
        try stdout.flush();
        return;
    }
    if (try is_valid_program(contents) == false) {
        try stdout.print("Unbalanced Brackets!! Please check your code.\n", .{});
        try stdout.flush();
        return;
    }

    const gpa = init.gpa;
    var list: std.ArrayList(u32) = .empty;
    defer list.deinit(gpa);

    var read_tape_index: u32 = 0;
    while (read_tape_index < contents.len) {
        const token = contents[read_tape_index];
        // std.debug.print("Current ReadIndex: {d}\n", .{read_tape_index});
        // std.debug.print("Token: {c}\n", .{token});
        switch (token) {
            '+' => {
                work_tape[work_tape_index] +%= 1;
                read_tape_index += 1;
            },
            '-' => {
                work_tape[work_tape_index] -%= 1;
                read_tape_index += 1;
            },
            '>' => {
                work_tape_index = (work_tape_index + tape_max_index + 1) % tape_max_index;
                read_tape_index += 1;
            },
            '<' => {
                work_tape_index = (work_tape_index + tape_max_index - 1) % tape_max_index;
                read_tape_index += 1;
            },
            '[' => {
                try list.append(gpa, @intCast(read_tape_index));
                read_tape_index += 1;
            },
            ']' => {
                if (work_tape[work_tape_index] == 0) {
                    read_tape_index += 1;
                } else {
                    read_tape_index = list.pop().?;
                }
            },
            '.' => {
                try stdout.print("{c}", .{work_tape[work_tape_index]});
                read_tape_index += 1;
            },
            ',' => {
                try stdout.print("Enter a character:", .{});
                if (try stdin.takeDelimiter('\n')) |user_input| {
                    if (user_input.len > 1) {
                        try stdout.print("Invalid input!! Only only single digit u8 compatiable input is valid.\n", .{});
                        try stdout.print("Ignoring the input!!\n", .{});
                    }
                    work_tape[work_tape_index] = user_input[0];
                }
                read_tape_index += 1;
            },
            '#' => {
                try stdout.print("The work_tape_index is at:{} with value:{d}\n", .{ work_tape_index, work_tape[work_tape_index] });
                try stdout.print("The read_tape_index is at:{} with input:{c}\n", .{ read_tape_index, token });
                read_tape_index += 1;
            },
            else => {
                read_tape_index += 1;
            },
        }
        // std.debug.print("List length: {d}\n", .{list.items.len});
    }

    try stdout.flush();
}

fn find_max_loop_depth(code_input: []const u8) u32 {
    var max_depth: u32 = 0;
    var current_depth: u32 = 0;

    for (code_input) |char| {
        if (char == '[') {
            current_depth += 1;
            if (current_depth > max_depth) {
                max_depth = current_depth;
            }
        } else if (char == ']') {
            current_depth -= 1;
        }
    }

    return max_depth;
}

fn is_valid_program(code_input: []const u8) !bool {
    var left_square_brackets_count: u32 = 0;
    var right_square_brackets_count: u32 = 0;

    for (code_input) |char| {
        if (char == '[') {
            left_square_brackets_count += 1;
        } else if (char == ']') {
            right_square_brackets_count += 1;
        }

        if (left_square_brackets_count < right_square_brackets_count) {
            return false;
        }
    }

    return left_square_brackets_count == right_square_brackets_count;
}

test "is_valid_program_tests" {
    try std.testing.expectEqual(true, is_valid_program("[]"));
}
