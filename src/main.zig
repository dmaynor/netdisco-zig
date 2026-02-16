const std = @import("std");
const netdisco = @import("netdisco_zig");

pub const version = netdisco.version;
pub const default_web_port = netdisco.default_web_port;
pub const default_config_file = netdisco.default_config_file;

pub fn main() !void {
    std.debug.print("Netdisco {s} - Network Management Tool (Zig Edition)\n", .{version});
    std.debug.print("\n", .{});
    std.debug.print("Available modes:\n", .{});
    std.debug.print("  --mode web       Start the web frontend server\n", .{});
    std.debug.print("  --mode backend   Start the backend job control daemon\n", .{});
    std.debug.print("  --mode discover  Discover a device (requires --device)\n", .{});
    std.debug.print("  --mode deploy    Deploy/upgrade the database schema\n", .{});
    std.debug.print("  --mode stats     Show database statistics\n", .{});
    std.debug.print("\n", .{});
    std.debug.print("Options:\n", .{});
    std.debug.print("  --config <path>  Configuration directory\n", .{});
    std.debug.print("  --device <ip>    Target device IP address\n", .{});
    std.debug.print("  --port <num>     Web server port (default: 5000)\n", .{});
    std.debug.print("  --debug          Enable debug logging\n", .{});
}

test "version is defined" {
    try std.testing.expect(version.len > 0);
}
