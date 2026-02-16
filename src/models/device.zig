/// Device model - represents a managed network device discovered via SNMP.
const std = @import("std");

pub const Device = struct {
    ip: []const u8,
    creation: ?[]const u8 = null,
    dns: ?[]const u8 = null,
    description: ?[]const u8 = null,
    uptime: ?i64 = null,
    contact: ?[]const u8 = null,
    name: ?[]const u8 = null,
    location: ?[]const u8 = null,
    layers: ?[]const u8 = null,
    ports: ?i32 = null,
    mac: ?[]const u8 = null,
    serial: ?[]const u8 = null,
    model: ?[]const u8 = null,
    ps1_type: ?[]const u8 = null,
    ps2_type: ?[]const u8 = null,
    ps1_status: ?[]const u8 = null,
    ps2_status: ?[]const u8 = null,
    fan: ?[]const u8 = null,
    slots: ?i32 = null,
    vendor: ?[]const u8 = null,
    os: ?[]const u8 = null,
    os_ver: ?[]const u8 = null,
    log: ?[]const u8 = null,
    snmp_ver: ?i32 = null,
    snmp_comm: ?[]const u8 = null,
    snmp_class: ?[]const u8 = null,
    vtp_domain: ?[]const u8 = null,
    last_discover: ?[]const u8 = null,
    last_macsuck: ?[]const u8 = null,
    last_arpnip: ?[]const u8 = null,

    /// Check if device has a specific OSI layer capability.
    /// Layers is a 7-character string where position 0 = layer 1.
    pub fn hasLayer(self: Device, layer: u8) bool {
        if (self.layers) |l| {
            if (layer >= 1 and layer <= 7 and l.len >= layer) {
                return l[layer - 1] == '1';
            }
        }
        return false;
    }

    /// Returns true if this device is a Layer 2 switch.
    pub fn isSwitch(self: Device) bool {
        return self.hasLayer(2);
    }

    /// Returns true if this device is a Layer 3 router.
    pub fn isRouter(self: Device) bool {
        return self.hasLayer(3);
    }

    /// Get a display name for this device (prefer DNS, then name, then IP).
    pub fn displayName(self: Device) []const u8 {
        if (self.dns) |d| {
            if (d.len > 0) return d;
        }
        if (self.name) |n| {
            if (n.len > 0) return n;
        }
        return self.ip;
    }
};

// ==================== hasLayer Tests ====================

test "Device.hasLayer - L2 switch" {
    const dev = Device{ .ip = "10.0.0.1", .layers = "0100000" };
    try std.testing.expect(!dev.hasLayer(1));
    try std.testing.expect(dev.hasLayer(2));
    try std.testing.expect(!dev.hasLayer(3));
}

test "Device.hasLayer - L3 router" {
    const dev = Device{ .ip = "10.0.0.1", .layers = "0010000" };
    try std.testing.expect(!dev.hasLayer(2));
    try std.testing.expect(dev.hasLayer(3));
    try std.testing.expect(!dev.hasLayer(4));
}

test "Device.hasLayer - L2+L3" {
    const dev = Device{ .ip = "10.0.0.1", .layers = "0110000" };
    try std.testing.expect(dev.hasLayer(2));
    try std.testing.expect(dev.hasLayer(3));
}

test "Device.hasLayer - all layers" {
    const dev = Device{ .ip = "10.0.0.1", .layers = "1111111" };
    var i: u8 = 1;
    while (i <= 7) : (i += 1) {
        try std.testing.expect(dev.hasLayer(i));
    }
}

test "Device.hasLayer - no layers set" {
    const dev = Device{ .ip = "10.0.0.1", .layers = "0000000" };
    var i: u8 = 1;
    while (i <= 7) : (i += 1) {
        try std.testing.expect(!dev.hasLayer(i));
    }
}

test "Device.hasLayer - null layers" {
    const dev = Device{ .ip = "10.0.0.1" };
    try std.testing.expect(!dev.hasLayer(1));
    try std.testing.expect(!dev.hasLayer(2));
    try std.testing.expect(!dev.hasLayer(7));
}

test "Device.hasLayer - layer 0 (invalid)" {
    const dev = Device{ .ip = "10.0.0.1", .layers = "1111111" };
    try std.testing.expect(!dev.hasLayer(0));
}

test "Device.hasLayer - layer 8 (invalid)" {
    const dev = Device{ .ip = "10.0.0.1", .layers = "1111111" };
    try std.testing.expect(!dev.hasLayer(8));
}

test "Device.hasLayer - multibit pattern 0010110" {
    const dev = Device{ .ip = "10.0.0.1", .layers = "0010110" };
    try std.testing.expect(!dev.hasLayer(1));
    try std.testing.expect(!dev.hasLayer(2));
    try std.testing.expect(dev.hasLayer(3));
    try std.testing.expect(!dev.hasLayer(4));
    try std.testing.expect(dev.hasLayer(5));
    try std.testing.expect(dev.hasLayer(6));
    try std.testing.expect(!dev.hasLayer(7));
}

test "Device.hasLayer - layer 7 only" {
    const dev = Device{ .ip = "10.0.0.1", .layers = "0000001" };
    try std.testing.expect(!dev.hasLayer(6));
    try std.testing.expect(dev.hasLayer(7));
}

// ==================== isSwitch / isRouter Tests ====================

test "Device.isSwitch - true for L2" {
    const dev = Device{ .ip = "10.0.0.1", .layers = "0100000" };
    try std.testing.expect(dev.isSwitch());
    try std.testing.expect(!dev.isRouter());
}

test "Device.isRouter - true for L3" {
    const dev = Device{ .ip = "10.0.0.1", .layers = "0010000" };
    try std.testing.expect(!dev.isSwitch());
    try std.testing.expect(dev.isRouter());
}

test "Device is both switch and router" {
    const dev = Device{ .ip = "10.0.0.1", .layers = "0110000" };
    try std.testing.expect(dev.isSwitch());
    try std.testing.expect(dev.isRouter());
}

test "Device is neither switch nor router" {
    const dev = Device{ .ip = "10.0.0.1", .layers = "0000000" };
    try std.testing.expect(!dev.isSwitch());
    try std.testing.expect(!dev.isRouter());
}

// ==================== displayName Tests ====================

test "Device.displayName - prefers DNS" {
    const dev = Device{ .ip = "10.0.0.1", .dns = "switch.example.com", .name = "SW-01" };
    try std.testing.expectEqualStrings("switch.example.com", dev.displayName());
}

test "Device.displayName - falls back to name" {
    const dev = Device{ .ip = "10.0.0.1", .name = "SW-01" };
    try std.testing.expectEqualStrings("SW-01", dev.displayName());
}

test "Device.displayName - falls back to IP" {
    const dev = Device{ .ip = "10.0.0.1" };
    try std.testing.expectEqualStrings("10.0.0.1", dev.displayName());
}

test "Device.displayName - skips empty DNS" {
    const dev = Device{ .ip = "10.0.0.1", .dns = "", .name = "CORE-01" };
    try std.testing.expectEqualStrings("CORE-01", dev.displayName());
}

test "Device.displayName - skips empty DNS and name" {
    const dev = Device{ .ip = "10.0.0.1", .dns = "", .name = "" };
    try std.testing.expectEqualStrings("10.0.0.1", dev.displayName());
}

// ==================== Struct Construction Tests ====================

test "Device - default optional fields are null" {
    const dev = Device{ .ip = "10.0.0.1" };
    try std.testing.expect(dev.dns == null);
    try std.testing.expect(dev.description == null);
    try std.testing.expect(dev.uptime == null);
    try std.testing.expect(dev.contact == null);
    try std.testing.expect(dev.name == null);
    try std.testing.expect(dev.location == null);
    try std.testing.expect(dev.layers == null);
    try std.testing.expect(dev.ports == null);
    try std.testing.expect(dev.mac == null);
    try std.testing.expect(dev.serial == null);
    try std.testing.expect(dev.model == null);
    try std.testing.expect(dev.vendor == null);
    try std.testing.expect(dev.os == null);
    try std.testing.expect(dev.os_ver == null);
    try std.testing.expect(dev.snmp_ver == null);
    try std.testing.expect(dev.snmp_comm == null);
    try std.testing.expect(dev.last_discover == null);
}

test "Device - full construction" {
    const dev = Device{
        .ip = "10.0.0.1",
        .dns = "core-switch.example.com",
        .description = "Cisco IOS Software, C3750",
        .uptime = 123456789,
        .contact = "noc@example.com",
        .name = "CORE-SW-01",
        .location = "DC1, Row B",
        .layers = "0110000",
        .ports = 48,
        .mac = "00:11:22:33:44:55",
        .serial = "FOC12345",
        .model = "WS-C3750-48T",
        .vendor = "cisco",
        .os = "IOS",
        .os_ver = "15.2(4)E",
        .snmp_ver = 2,
        .snmp_comm = "public",
    };
    try std.testing.expectEqualStrings("10.0.0.1", dev.ip);
    try std.testing.expectEqual(@as(i32, 48), dev.ports.?);
    try std.testing.expectEqual(@as(i64, 123456789), dev.uptime.?);
    try std.testing.expectEqualStrings("cisco", dev.vendor.?);
    try std.testing.expect(dev.isSwitch());
    try std.testing.expect(dev.isRouter());
    try std.testing.expectEqualStrings("core-switch.example.com", dev.displayName());
}
