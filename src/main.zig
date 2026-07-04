const std = @import("std");

pub fn panic(msg: []const u8, error_return_trace: ?*std.builtin.StackTrace, ret_addr: ?usize) noreturn {
    _ = msg; _ = error_return_trace; _ = ret_addr;
    while (true) {}
}

const UART0_FIFO_REG: *volatile u32 = @ptrFromInt(0x3FF40000);
const UART0_STATUS_REG: *volatile u32 = @ptrFromInt(0x3FF4001C);

fn uart_putc(c: u8) void {
    while ((UART0_STATUS_REG.* & 0x000000FF) >= 128) {}
    UART0_FIFO_REG.* = c;
}

fn uart_puts(str: []const u8) void {
    for (str) |c| {
        uart_putc(c);
    }
}

fn call_start_cpu0() noreturn {
  
    @export(&call_start_cpu0, .{ .name = "call_start_cpu0", .linkage = .strong });

    var tick: f32 = 0.0;

    uart_puts("Pure Zig Bare-Metal Firmware Started on ESP32-WROVER-E!\r\n");

    while (true) {
        tick += 0.1;
        const raw_sin = std.math.sin(tick);
        const score = (raw_sin + 1.0) / 2.0;

        var buf: [32]u8 = undefined;
        if (std.fmt.bufPrint(&buf, "{d:.2}\r\n", .{score})) |str| {
            uart_puts(str);
        } else |_| {}

        var i: u32 = 0;
        while (i < 2_000_000) : (i += 1) {
            asm volatile ("nop");
        }
    }
}
