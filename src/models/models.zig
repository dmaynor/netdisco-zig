/// Netdisco database models.
/// Each model maps to a PostgreSQL table.
const std = @import("std");

pub const Device = @import("device.zig").Device;
pub const DevicePort = @import("device_port.zig").DevicePort;
pub const DeviceIp = @import("device_ip.zig").DeviceIp;
pub const DeviceModule = @import("device_module.zig").DeviceModule;
pub const DeviceVlan = @import("device_vlan.zig").DeviceVlan;
pub const DevicePortVlan = @import("device_port_vlan.zig").DevicePortVlan;
pub const DevicePortPower = @import("device_port_power.zig").DevicePortPower;
pub const DevicePortLog = @import("device_port_log.zig").DevicePortLog;
pub const DevicePower = @import("device_power.zig").DevicePower;
pub const Node = @import("node.zig").Node;
pub const NodeIp = @import("node_ip.zig").NodeIp;
pub const NodeNbt = @import("node_nbt.zig").NodeNbt;
pub const Admin = @import("admin.zig").Admin;
pub const JobStatus = @import("admin.zig").JobStatus;
pub const User = @import("user.zig").User;
pub const Oui = @import("oui.zig").Oui;

test "models compile" {
    _ = @import("device.zig");
    _ = @import("device_port.zig");
    _ = @import("device_ip.zig");
    _ = @import("device_module.zig");
    _ = @import("device_vlan.zig");
    _ = @import("device_port_vlan.zig");
    _ = @import("device_port_power.zig");
    _ = @import("device_port_log.zig");
    _ = @import("device_power.zig");
    _ = @import("node.zig");
    _ = @import("node_ip.zig");
    _ = @import("node_nbt.zig");
    _ = @import("admin.zig");
    _ = @import("user.zig");
    _ = @import("oui.zig");
}

test "all model types are distinct" {
    // Verify we can construct one of each
    const dev = Device{ .ip = "10.0.0.1" };
    try std.testing.expectEqualStrings("10.0.0.1", dev.ip);

    const node = Node{ .mac = "00:11:22:33:44:55", .switch_ip = "10.0.0.1", .port = "Gi0/1" };
    try std.testing.expectEqualStrings("00:11:22:33:44:55", node.mac);

    const user = User{ .username = "admin" };
    try std.testing.expectEqualStrings("admin", user.username);

    const admin = Admin{};
    try std.testing.expect(admin.job == null);

    const port = DevicePort{ .ip = "10.0.0.1", .port = "Gi0/1" };
    try std.testing.expectEqualStrings("Gi0/1", port.port);

    const vlan = DeviceVlan{ .ip = "10.0.0.1", .vlan = 100 };
    try std.testing.expectEqual(@as(i32, 100), vlan.vlan);

    const oui = Oui{ .oui = "001122" };
    try std.testing.expectEqualStrings("001122", oui.oui);
}
