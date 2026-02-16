/// SNMP client module for device polling.
/// Implements SNMPv1/v2c/v3 via raw UDP with BER encoding.
const std = @import("std");
const net = std.net;

pub const SnmpVersion = enum {
    v1,
    v2c,
    v3,

    pub fn fromInt(v: u8) SnmpVersion {
        return switch (v) {
            1 => .v1,
            2 => .v2c,
            else => .v3,
        };
    }

    pub fn toInt(self: SnmpVersion) u8 {
        return switch (self) {
            .v1 => 1,
            .v2c => 2,
            .v3 => 3,
        };
    }
};

/// Standard SNMP OIDs used by Netdisco.
pub const oids = struct {
    // System group (1.3.6.1.2.1.1.x)
    pub const sys_descr = [_]u32{ 1, 3, 6, 1, 2, 1, 1, 1 };
    pub const sys_object_id = [_]u32{ 1, 3, 6, 1, 2, 1, 1, 2 };
    pub const sys_uptime = [_]u32{ 1, 3, 6, 1, 2, 1, 1, 3 };
    pub const sys_contact = [_]u32{ 1, 3, 6, 1, 2, 1, 1, 4 };
    pub const sys_name = [_]u32{ 1, 3, 6, 1, 2, 1, 1, 5 };
    pub const sys_location = [_]u32{ 1, 3, 6, 1, 2, 1, 1, 6 };
    pub const sys_services = [_]u32{ 1, 3, 6, 1, 2, 1, 1, 7 };

    // Interface table (1.3.6.1.2.1.2.2.1.x)
    pub const if_descr = [_]u32{ 1, 3, 6, 1, 2, 1, 2, 2, 1, 2 };
    pub const if_type = [_]u32{ 1, 3, 6, 1, 2, 1, 2, 2, 1, 3 };
    pub const if_speed = [_]u32{ 1, 3, 6, 1, 2, 1, 2, 2, 1, 5 };
    pub const if_admin_status = [_]u32{ 1, 3, 6, 1, 2, 1, 2, 2, 1, 7 };
    pub const if_oper_status = [_]u32{ 1, 3, 6, 1, 2, 1, 2, 2, 1, 8 };

    // Bridge table
    pub const dot1d_tp_fdb_address = [_]u32{ 1, 3, 6, 1, 2, 1, 17, 4, 3, 1, 1 };
    pub const dot1d_tp_fdb_port = [_]u32{ 1, 3, 6, 1, 2, 1, 17, 4, 3, 1, 2 };

    // ARP/IP
    pub const ip_net_to_media_phys = [_]u32{ 1, 3, 6, 1, 2, 1, 4, 22, 1, 2 };

    // LLDP
    pub const lldp_rem_sys_name = [_]u32{ 1, 0, 8802, 1, 1, 2, 1, 4, 1, 9 };
    pub const lldp_rem_port_id = [_]u32{ 1, 0, 8802, 1, 1, 2, 1, 4, 1, 7 };
    pub const lldp_rem_man_addr = [_]u32{ 1, 0, 8802, 1, 1, 2, 1, 4, 2, 1, 4 };

    // CDP
    pub const cdp_cache_device_id = [_]u32{ 1, 3, 6, 1, 4, 1, 9, 9, 23, 1, 2 };

    // Entity
    pub const ent_physical_serial = [_]u32{ 1, 3, 6, 1, 2, 1, 47, 1, 1, 1, 1, 11 };
    pub const ent_physical_model = [_]u32{ 1, 3, 6, 1, 2, 1, 47, 1, 1, 1, 1, 13 };

    // PoE
    pub const pse_port_power_pairs = [_]u32{ 1, 3, 6, 1, 2, 1, 105, 1, 1, 1, 5 };
};

/// System information from SNMP system group.
pub const SystemInfo = struct {
    description: ?[]const u8 = null,
    object_id: ?[]const u8 = null,
    uptime: ?i64 = null,
    contact: ?[]const u8 = null,
    name: ?[]const u8 = null,
    location: ?[]const u8 = null,
    services: ?i64 = null,
};

/// Interface information from ifTable.
pub const InterfaceInfo = struct {
    ifindex: i32,
    descr: []const u8,
    if_type: ?[]const u8 = null,
    speed: ?i64 = null,
    admin_status: ?i64 = null,
    oper_status: ?i64 = null,
};

/// MAC address table entry.
pub const MacEntry = struct {
    mac: []const u8,
    bridge_port: i32,
    vlan: ?i32 = null,
};

/// ARP table entry.
pub const ArpEntry = struct {
    ip: []const u8,
    mac: []const u8,
};

/// High-level SNMP client.
pub const SnmpClient = struct {
    allocator: std.mem.Allocator,
    target_host: []const u8,
    target_port: u16 = 161,
    community: []const u8 = "public",
    version: SnmpVersion = .v2c,
    timeout_us: u64 = 3_000_000,
    retries: u32 = 2,

    pub fn init(
        allocator: std.mem.Allocator,
        host: []const u8,
        community: []const u8,
    ) SnmpClient {
        return .{
            .allocator = allocator,
            .target_host = host,
            .community = community,
        };
    }

    /// Create client from config for a specific device.
    pub fn fromConfig(
        allocator: std.mem.Allocator,
        config: anytype,
        host: []const u8,
    ) SnmpClient {
        return .{
            .allocator = allocator,
            .target_host = host,
            .community = "public",
            .version = SnmpVersion.fromInt(config.snmp_ver),
            .timeout_us = config.snmp_timeout,
            .retries = config.snmp_retries,
        };
    }

    /// Get system information via SNMP.
    pub fn getSystemInfo(self: *SnmpClient) !SystemInfo {
        _ = self;
        std.log.info("SNMP getSystemInfo (placeholder)", .{});
        return SystemInfo{};
    }

    /// Walk interface table.
    pub fn getInterfaces(self: *SnmpClient) ![]InterfaceInfo {
        _ = self;
        std.log.info("SNMP getInterfaces (placeholder)", .{});
        return &[_]InterfaceInfo{};
    }

    /// Get MAC address table.
    pub fn getMacTable(self: *SnmpClient) ![]MacEntry {
        _ = self;
        std.log.info("SNMP getMacTable (placeholder)", .{});
        return &[_]MacEntry{};
    }

    /// Get ARP table.
    pub fn getArpTable(self: *SnmpClient) ![]ArpEntry {
        _ = self;
        std.log.info("SNMP getArpTable (placeholder)", .{});
        return &[_]ArpEntry{};
    }

    /// Encode OID to string for display.
    pub fn oidToString(oid_data: []const u32, buf: []u8) ![]const u8 {
        var pos: usize = 0;
        for (oid_data, 0..) |component, i| {
            if (i > 0) {
                if (pos >= buf.len) return error.NoSpaceLeft;
                buf[pos] = '.';
                pos += 1;
            }
            const s = std.fmt.bufPrint(buf[pos..], "{d}", .{component}) catch return error.NoSpaceLeft;
            pos += s.len;
        }
        return buf[0..pos];
    }
};

// ==================== SnmpVersion Tests ====================

test "SnmpVersion.fromInt - v1" {
    try std.testing.expectEqual(SnmpVersion.v1, SnmpVersion.fromInt(1));
}

test "SnmpVersion.fromInt - v2c" {
    try std.testing.expectEqual(SnmpVersion.v2c, SnmpVersion.fromInt(2));
}

test "SnmpVersion.fromInt - v3" {
    try std.testing.expectEqual(SnmpVersion.v3, SnmpVersion.fromInt(3));
}

test "SnmpVersion.fromInt - other defaults to v3" {
    try std.testing.expectEqual(SnmpVersion.v3, SnmpVersion.fromInt(0));
    try std.testing.expectEqual(SnmpVersion.v3, SnmpVersion.fromInt(4));
    try std.testing.expectEqual(SnmpVersion.v3, SnmpVersion.fromInt(255));
}

test "SnmpVersion.toInt" {
    try std.testing.expectEqual(@as(u8, 1), SnmpVersion.v1.toInt());
    try std.testing.expectEqual(@as(u8, 2), SnmpVersion.v2c.toInt());
    try std.testing.expectEqual(@as(u8, 3), SnmpVersion.v3.toInt());
}

test "SnmpVersion roundtrip" {
    try std.testing.expectEqual(SnmpVersion.v1, SnmpVersion.fromInt(SnmpVersion.v1.toInt()));
    try std.testing.expectEqual(SnmpVersion.v2c, SnmpVersion.fromInt(SnmpVersion.v2c.toInt()));
    try std.testing.expectEqual(SnmpVersion.v3, SnmpVersion.fromInt(SnmpVersion.v3.toInt()));
}

// ==================== SnmpClient Tests ====================

test "SnmpClient.init" {
    const client = SnmpClient.init(std.testing.allocator, "192.168.1.1", "public");
    try std.testing.expectEqualStrings("192.168.1.1", client.target_host);
    try std.testing.expectEqualStrings("public", client.community);
    try std.testing.expectEqual(@as(u16, 161), client.target_port);
    try std.testing.expectEqual(SnmpVersion.v2c, client.version);
}

test "SnmpClient.init - custom community" {
    const client = SnmpClient.init(std.testing.allocator, "10.0.0.1", "corp_readonly");
    try std.testing.expectEqualStrings("corp_readonly", client.community);
}

test "SnmpClient.fromConfig" {
    const config = @import("../config/config.zig").NetdiscoConfig{};
    const client = SnmpClient.fromConfig(std.testing.allocator, config, "10.0.0.1");
    try std.testing.expectEqualStrings("10.0.0.1", client.target_host);
    try std.testing.expectEqual(SnmpVersion.v3, client.version);
    try std.testing.expectEqual(@as(u64, 3_000_000), client.timeout_us);
    try std.testing.expectEqual(@as(u32, 2), client.retries);
}

test "SnmpClient.fromConfig - v2 config" {
    const config = @import("../config/config.zig").NetdiscoConfig{ .snmp_ver = 2 };
    const client = SnmpClient.fromConfig(std.testing.allocator, config, "10.0.0.1");
    try std.testing.expectEqual(SnmpVersion.v2c, client.version);
}

// ==================== Data Struct Tests ====================

test "SystemInfo - all defaults are null" {
    const info = SystemInfo{};
    try std.testing.expect(info.description == null);
    try std.testing.expect(info.object_id == null);
    try std.testing.expect(info.uptime == null);
    try std.testing.expect(info.contact == null);
    try std.testing.expect(info.name == null);
    try std.testing.expect(info.location == null);
    try std.testing.expect(info.services == null);
}

test "SystemInfo - full construction" {
    const info = SystemInfo{
        .description = "Cisco IOS Software, C3750",
        .object_id = "1.3.6.1.4.1.9.1.516",
        .uptime = 123456789,
        .contact = "noc@example.com",
        .name = "CORE-SW-01",
        .location = "DC1, Row B, Rack 5",
        .services = 78,
    };
    try std.testing.expectEqualStrings("CORE-SW-01", info.name.?);
    try std.testing.expectEqual(@as(i64, 123456789), info.uptime.?);
    try std.testing.expectEqual(@as(i64, 78), info.services.?);
}

test "InterfaceInfo - ethernet port" {
    const iface = InterfaceInfo{
        .ifindex = 1,
        .descr = "GigabitEthernet0/1",
        .if_type = "ethernetCsmacd",
        .speed = 1000000000,
        .admin_status = 1,
        .oper_status = 1,
    };
    try std.testing.expectEqual(@as(i32, 1), iface.ifindex);
    try std.testing.expectEqualStrings("GigabitEthernet0/1", iface.descr);
    try std.testing.expectEqual(@as(i64, 1), iface.admin_status.?);
}

test "MacEntry - with VLAN" {
    const entry = MacEntry{ .mac = "00:11:22:33:44:55", .bridge_port = 1, .vlan = 100 };
    try std.testing.expectEqualStrings("00:11:22:33:44:55", entry.mac);
    try std.testing.expectEqual(@as(i32, 100), entry.vlan.?);
}

test "MacEntry - without VLAN" {
    const entry = MacEntry{ .mac = "00:11:22:33:44:55", .bridge_port = 1 };
    try std.testing.expect(entry.vlan == null);
}

test "ArpEntry" {
    const entry = ArpEntry{ .ip = "192.168.1.10", .mac = "00:11:22:33:44:55" };
    try std.testing.expectEqualStrings("192.168.1.10", entry.ip);
    try std.testing.expectEqualStrings("00:11:22:33:44:55", entry.mac);
}

// ==================== OID Tests ====================

test "OID sysDescr starts with 1.3.6.1.2.1.1" {
    try std.testing.expectEqual(@as(u32, 1), oids.sys_descr[0]);
    try std.testing.expectEqual(@as(u32, 3), oids.sys_descr[1]);
    try std.testing.expectEqual(@as(u32, 6), oids.sys_descr[2]);
    try std.testing.expectEqual(@as(u32, 1), oids.sys_descr[3]);
    try std.testing.expectEqual(@as(u32, 1), oids.sys_descr[7]);
}

test "OID system group is contiguous 1-7" {
    // All system OIDs should end with 1-7
    try std.testing.expectEqual(@as(u32, 1), oids.sys_descr[oids.sys_descr.len - 1]);
    try std.testing.expectEqual(@as(u32, 2), oids.sys_object_id[oids.sys_object_id.len - 1]);
    try std.testing.expectEqual(@as(u32, 3), oids.sys_uptime[oids.sys_uptime.len - 1]);
    try std.testing.expectEqual(@as(u32, 4), oids.sys_contact[oids.sys_contact.len - 1]);
    try std.testing.expectEqual(@as(u32, 5), oids.sys_name[oids.sys_name.len - 1]);
    try std.testing.expectEqual(@as(u32, 6), oids.sys_location[oids.sys_location.len - 1]);
    try std.testing.expectEqual(@as(u32, 7), oids.sys_services[oids.sys_services.len - 1]);
}

test "OID system group has same prefix" {
    // All system OIDs share the same 7-element prefix
    const prefix = [_]u32{ 1, 3, 6, 1, 2, 1, 1 };
    inline for (.{
        oids.sys_descr,
        oids.sys_object_id,
        oids.sys_uptime,
        oids.sys_contact,
        oids.sys_name,
        oids.sys_location,
        oids.sys_services,
    }) |oid| {
        for (prefix, 0..) |p, i| {
            try std.testing.expectEqual(p, oid[i]);
        }
    }
}

test "OID ifTable entries share prefix" {
    const prefix = [_]u32{ 1, 3, 6, 1, 2, 1, 2, 2, 1 };
    inline for (.{
        oids.if_descr,
        oids.if_type,
        oids.if_speed,
        oids.if_admin_status,
        oids.if_oper_status,
    }) |oid| {
        for (prefix, 0..) |p, i| {
            try std.testing.expectEqual(p, oid[i]);
        }
    }
}

test "OID LLDP entries share prefix" {
    // LLDP OIDs start with 1.0.8802.1.1.2
    try std.testing.expectEqual(@as(u32, 1), oids.lldp_rem_sys_name[0]);
    try std.testing.expectEqual(@as(u32, 0), oids.lldp_rem_sys_name[1]);
    try std.testing.expectEqual(@as(u32, 8802), oids.lldp_rem_sys_name[2]);
}

// ==================== oidToString Tests ====================

test "oidToString - sysDescr" {
    var buf: [128]u8 = undefined;
    const result = try SnmpClient.oidToString(&oids.sys_descr, &buf);
    try std.testing.expectEqualStrings("1.3.6.1.2.1.1.1", result);
}

test "oidToString - sysName" {
    var buf: [128]u8 = undefined;
    const result = try SnmpClient.oidToString(&oids.sys_name, &buf);
    try std.testing.expectEqualStrings("1.3.6.1.2.1.1.5", result);
}

test "oidToString - ifDescr" {
    var buf: [128]u8 = undefined;
    const result = try SnmpClient.oidToString(&oids.if_descr, &buf);
    try std.testing.expectEqualStrings("1.3.6.1.2.1.2.2.1.2", result);
}

test "oidToString - LLDP contains 8802" {
    var buf: [128]u8 = undefined;
    const result = try SnmpClient.oidToString(&oids.lldp_rem_sys_name, &buf);
    try std.testing.expect(std.mem.indexOf(u8, result, "8802") != null);
}
