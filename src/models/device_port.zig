/// DevicePort model - physical/logical interface on a device.
const std = @import("std");

pub const DevicePort = struct {
    ip: []const u8,
    port: []const u8,
    creation: ?[]const u8 = null,
    descr: ?[]const u8 = null,
    up: ?[]const u8 = null,
    up_admin: ?[]const u8 = null,
    port_type: ?[]const u8 = null,
    duplex: ?[]const u8 = null,
    duplex_admin: ?[]const u8 = null,
    speed: ?[]const u8 = null,
    name: ?[]const u8 = null,
    mac: ?[]const u8 = null,
    mtu: ?i32 = null,
    stp: ?[]const u8 = null,
    remote_ip: ?[]const u8 = null,
    remote_port: ?[]const u8 = null,
    remote_type: ?[]const u8 = null,
    remote_id: ?[]const u8 = null,
    vlan: ?[]const u8 = null,
    pvid: ?i32 = null,
    lastchange: ?i64 = null,
    ifindex: ?i32 = null,
    is_uplink: ?bool = null,

    /// Check if port is operationally up.
    pub fn isUp(self: DevicePort) bool {
        if (self.up) |u| {
            return std.mem.eql(u8, u, "up");
        }
        return false;
    }

    /// Check if port is administratively enabled.
    pub fn isAdminUp(self: DevicePort) bool {
        if (self.up_admin) |u| {
            return std.mem.eql(u8, u, "up");
        }
        return false;
    }

    /// Check if port has a neighbor (remote device).
    pub fn hasNeighbor(self: DevicePort) bool {
        return self.remote_ip != null;
    }

    /// Check if port is a trunk (has VLAN tagging).
    pub fn isTrunk(self: DevicePort) bool {
        if (self.port_type) |pt| {
            return std.mem.eql(u8, pt, "trunk") or std.mem.eql(u8, pt, "dot1q-tunnel");
        }
        return false;
    }
};

// ==================== isUp Tests ====================

test "DevicePort.isUp - up" {
    const port = DevicePort{ .ip = "10.0.0.1", .port = "Gi0/1", .up = "up" };
    try std.testing.expect(port.isUp());
}

test "DevicePort.isUp - down" {
    const port = DevicePort{ .ip = "10.0.0.1", .port = "Gi0/1", .up = "down" };
    try std.testing.expect(!port.isUp());
}

test "DevicePort.isUp - null" {
    const port = DevicePort{ .ip = "10.0.0.1", .port = "Gi0/1" };
    try std.testing.expect(!port.isUp());
}

test "DevicePort.isAdminUp - up" {
    const port = DevicePort{ .ip = "10.0.0.1", .port = "Gi0/1", .up_admin = "up" };
    try std.testing.expect(port.isAdminUp());
}

test "DevicePort.isAdminUp - down (admin disabled)" {
    const port = DevicePort{ .ip = "10.0.0.1", .port = "Gi0/1", .up_admin = "down" };
    try std.testing.expect(!port.isAdminUp());
}

// ==================== hasNeighbor Tests ====================

test "DevicePort.hasNeighbor - with neighbor" {
    const port = DevicePort{ .ip = "10.0.0.1", .port = "Gi0/1", .remote_ip = "10.0.0.2" };
    try std.testing.expect(port.hasNeighbor());
}

test "DevicePort.hasNeighbor - without neighbor" {
    const port = DevicePort{ .ip = "10.0.0.1", .port = "Gi0/1" };
    try std.testing.expect(!port.hasNeighbor());
}

// ==================== isTrunk Tests ====================

test "DevicePort.isTrunk - trunk type" {
    const port = DevicePort{ .ip = "10.0.0.1", .port = "Gi0/1", .port_type = "trunk" };
    try std.testing.expect(port.isTrunk());
}

test "DevicePort.isTrunk - access type" {
    const port = DevicePort{ .ip = "10.0.0.1", .port = "Gi0/1", .port_type = "access" };
    try std.testing.expect(!port.isTrunk());
}

test "DevicePort.isTrunk - null type" {
    const port = DevicePort{ .ip = "10.0.0.1", .port = "Gi0/1" };
    try std.testing.expect(!port.isTrunk());
}

// ==================== Full Construction ====================

test "DevicePort - full uplink port" {
    const port = DevicePort{
        .ip = "10.0.0.1",
        .port = "GigabitEthernet0/1",
        .descr = "Uplink to Core",
        .up = "up",
        .up_admin = "up",
        .port_type = "trunk",
        .speed = "1000",
        .remote_ip = "10.0.0.2",
        .remote_port = "GigabitEthernet0/24",
        .is_uplink = true,
        .ifindex = 1,
        .pvid = 1,
    };
    try std.testing.expect(port.isUp());
    try std.testing.expect(port.isAdminUp());
    try std.testing.expect(port.hasNeighbor());
    try std.testing.expect(port.isTrunk());
    try std.testing.expect(port.is_uplink.?);
}
