/// Node model - MAC addresses seen on switch ports.
const std = @import("std");

pub const Node = struct {
    mac: []const u8,
    switch_ip: []const u8,
    port: []const u8,
    vlan: ?[]const u8 = null,
    active: ?bool = null,
    oui: ?[]const u8 = null,
    time_first: ?[]const u8 = null,
    time_recent: ?[]const u8 = null,
    time_last: ?[]const u8 = null,

    /// Extract OUI from MAC address (first 6 hex chars, uppercased).
    pub fn extractOui(mac: []const u8) [6]u8 {
        var result: [6]u8 = .{ '0', '0', '0', '0', '0', '0' };
        var idx: usize = 0;
        for (mac) |c| {
            if (idx >= 6) break;
            if (std.ascii.isHex(c)) {
                result[idx] = std.ascii.toUpper(c);
                idx += 1;
            }
        }
        return result;
    }
};

// ==================== extractOui Tests ====================

test "Node.extractOui - colon-separated" {
    const oui = Node.extractOui("00:11:22:33:44:55");
    try std.testing.expectEqualStrings("001122", &oui);
}

test "Node.extractOui - dash-separated" {
    const oui = Node.extractOui("00-11-22-33-44-55");
    try std.testing.expectEqualStrings("001122", &oui);
}

test "Node.extractOui - dot-separated (Cisco)" {
    const oui = Node.extractOui("0011.2233.4455");
    try std.testing.expectEqualStrings("001122", &oui);
}

test "Node.extractOui - compact (no separators)" {
    const oui = Node.extractOui("001122334455");
    try std.testing.expectEqualStrings("001122", &oui);
}

test "Node.extractOui - lowercase input" {
    const oui = Node.extractOui("aa:bb:cc:dd:ee:ff");
    try std.testing.expectEqualStrings("AABBCC", &oui);
}

test "Node.extractOui - mixed case" {
    const oui = Node.extractOui("aA:bB:cC:dD:eE:fF");
    try std.testing.expectEqualStrings("AABBCC", &oui);
}

test "Node.extractOui - uppercase input" {
    const oui = Node.extractOui("AA:BB:CC:DD:EE:FF");
    try std.testing.expectEqualStrings("AABBCC", &oui);
}

test "Node.extractOui - all zeros" {
    const oui = Node.extractOui("00:00:00:00:00:00");
    try std.testing.expectEqualStrings("000000", &oui);
}

test "Node.extractOui - all ff" {
    const oui = Node.extractOui("ff:ff:ff:ff:ff:ff");
    try std.testing.expectEqualStrings("FFFFFF", &oui);
}

// ==================== Struct Tests ====================

test "Node - default optional fields" {
    const node = Node{ .mac = "00:11:22:33:44:55", .switch_ip = "10.0.0.1", .port = "Gi0/1" };
    try std.testing.expect(node.vlan == null);
    try std.testing.expect(node.active == null);
    try std.testing.expect(node.oui == null);
    try std.testing.expect(node.time_first == null);
}

test "Node - full construction" {
    const node = Node{
        .mac = "00:11:22:33:44:55",
        .switch_ip = "10.0.0.1",
        .port = "GigabitEthernet0/1",
        .vlan = "100",
        .active = true,
        .oui = "001122",
        .time_first = "2024-01-01 00:00:00",
        .time_recent = "2024-06-15 12:30:00",
        .time_last = "2024-06-15 12:30:00",
    };
    try std.testing.expectEqualStrings("00:11:22:33:44:55", node.mac);
    try std.testing.expectEqualStrings("10.0.0.1", node.switch_ip);
    try std.testing.expectEqualStrings("GigabitEthernet0/1", node.port);
    try std.testing.expect(node.active.?);
    try std.testing.expectEqualStrings("100", node.vlan.?);
}
