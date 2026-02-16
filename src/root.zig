/// Netdisco - Network Management Tool (Zig Edition)
///
/// Core library module exposing all submodules for the Netdisco application.
const std = @import("std");

pub const models = @import("models/models.zig");
pub const config = @import("config/config.zig");
pub const db = @import("db/db.zig");
pub const snmp = @import("snmp/snmp.zig");
pub const web = @import("web/web.zig");
pub const backend = @import("backend/backend.zig");
pub const worker = @import("worker/worker.zig");
pub const util = @import("util/util.zig");

pub const version = "3.0.0";
pub const default_web_port: u16 = 5000;
pub const default_backend_port: u16 = 5001;
pub const default_config_file: []const u8 = "config.yml";

// ==================== Module Compilation Tests ====================

test "all modules compile" {
    _ = models;
    _ = config;
    _ = db;
    _ = snmp;
    _ = web;
    _ = backend;
    _ = worker;
    _ = util;
}

// ==================== Constants Tests ====================

test "version is 3.0.0" {
    try std.testing.expectEqualStrings("3.0.0", version);
}

test "default_web_port is 5000" {
    try std.testing.expectEqual(@as(u16, 5000), default_web_port);
}

test "default_backend_port is 5001" {
    try std.testing.expectEqual(@as(u16, 5001), default_backend_port);
}

test "default_config_file is config.yml" {
    try std.testing.expectEqualStrings("config.yml", default_config_file);
}

// ==================== Cross-Module Integration Tests ====================

test "discovery workflow - config to SNMP client" {
    const cfg = config.NetdiscoConfig{};
    const client = snmp.SnmpClient.fromConfig(std.testing.allocator, cfg, "10.0.0.1");
    try std.testing.expectEqualStrings("10.0.0.1", client.target_host);
    try std.testing.expectEqual(snmp.SnmpVersion.v3, client.version);
}

test "discovery workflow - system info to device" {
    const sys_info = snmp.SystemInfo{
        .description = "Cisco IOS Software, C3750",
        .name = "CORE-SW-01",
        .uptime = 123456789,
        .services = 78,
    };

    const dev = models.Device{
        .ip = "10.0.0.1",
        .description = sys_info.description,
        .name = sys_info.name,
        .uptime = sys_info.uptime,
        .layers = "0110000", // L2+L3
    };
    try std.testing.expectEqualStrings("CORE-SW-01", dev.displayName());
    try std.testing.expect(dev.isSwitch());
    try std.testing.expect(dev.isRouter());
}

test "macsuck workflow - MAC entry to node" {
    const mac_entry = snmp.MacEntry{
        .mac = "00:11:22:33:44:55",
        .bridge_port = 1,
        .vlan = 100,
    };

    const oui = models.Node.extractOui(mac_entry.mac);

    const node = models.Node{
        .mac = mac_entry.mac,
        .switch_ip = "10.0.0.1",
        .port = "Gi0/1",
        .vlan = "100",
        .active = true,
        .oui = &oui,
    };
    try std.testing.expectEqualStrings("00:11:22:33:44:55", node.mac);
    try std.testing.expectEqualStrings("001122", node.oui.?);
}

test "job lifecycle workflow" {
    // Create a queued job
    var job = models.Admin{
        .job = 42,
        .device = "10.0.0.1",
        .action = "discover",
        .status = "queued",
    };
    try std.testing.expect(job.isPending());
    try std.testing.expect(!job.isComplete());

    // Dispatch through worker
    const result = worker.discover(job.device);
    try std.testing.expectEqualStrings("Discovery complete", result);

    // Mark as complete
    job.status = "done";
    job.log = "Discovered 48 interfaces";
    try std.testing.expect(!job.isPending());
    try std.testing.expect(job.isComplete());
}

test "job failure workflow" {
    var job = models.Admin{
        .job = 43,
        .action = "discover",
        .status = "queued",
    };
    try std.testing.expect(job.isPending());

    // Discover without device fails
    const result = worker.discover(job.device);
    try std.testing.expect(std.mem.indexOf(u8, result, "requires") != null);

    // Mark as error
    job.status = "error";
    job.log = "discover requires a device IP";
    try std.testing.expect(job.isComplete());
}

test "backend dispatch all known actions" {
    const cfg = config.NetdiscoConfig{};
    var be = backend.Backend.init(std.testing.allocator, cfg);

    for (backend.known_actions) |action| {
        if (worker.requiresDevice(action)) {
            const result = try be.dispatchJob(action, "10.0.0.1");
            try std.testing.expect(result.len > 0);
        } else if (worker.isBulkAction(action)) {
            const result = try be.dispatchJob(action, null);
            try std.testing.expect(result.len > 0);
        }
    }
}

test "MAC formatting through pipeline" {
    const raw_macs = [_][]const u8{
        "001122334455",
        "00:11:22:33:44:55",
        "00-11-22-33-44-55",
        "0011.2233.4455",
        "AABBCCDDEEFF",
    };

    for (raw_macs) |raw| {
        var buf: [17]u8 = undefined;
        const formatted = try util.formatMacIeee(raw, &buf);
        try std.testing.expectEqual(@as(usize, 17), formatted.len);

        const oui = models.Node.extractOui(raw);
        try std.testing.expectEqual(@as(usize, 6), oui.len);
    }
}

test "permission checking workflow" {
    // Empty lists = permit all
    const empty: []const []const u8 = &.{};
    try std.testing.expect(util.isPermitted("10.0.0.1", empty, empty));

    // With only list
    const only: []const []const u8 = &.{"10.0.0.1"};
    try std.testing.expect(util.isPermitted("10.0.0.1", only, empty));
    try std.testing.expect(!util.isPermitted("10.0.0.2", only, empty));

    // With no list
    const no: []const []const u8 = &.{"10.0.0.100"};
    try std.testing.expect(util.isPermitted("10.0.0.1", empty, no));
    try std.testing.expect(!util.isPermitted("10.0.0.100", empty, no));
}

test "web routing and search type detection" {
    const cfg = config.NetdiscoConfig{};
    var router = web.Router.init(std.testing.allocator, cfg);

    // Test routing
    const inv_result = try router.handleRequest("/inventory");
    try std.testing.expect(std.mem.indexOf(u8, inv_result, "inventory") != null);

    // Test search type detection
    try std.testing.expect(web.Router.isMacSearch("00:11:22:33:44:55"));
    try std.testing.expect(!web.Router.isMacSearch("10.0.0.1"));
    try std.testing.expect(web.Router.isIpSearch("10.0.0.1"));
    try std.testing.expect(!web.Router.isIpSearch("00:11:22:33:44:55"));
}

test "uptime formatting for device display" {
    // Simulate various device uptimes
    const test_cases = [_]struct { ticks: i64, contains: []const u8 }{
        .{ .ticks = 0, .contains = "00:00:00" },
        .{ .ticks = 100, .contains = "00:00:01" },
        .{ .ticks = 360000, .contains = "01:00:00" },
        .{ .ticks = 8640000, .contains = "day(s)" },
    };

    for (test_cases) |tc| {
        var buf: [128]u8 = undefined;
        const result = try util.formatUptime(tc.ticks, &buf);
        try std.testing.expect(std.mem.indexOf(u8, result, tc.contains) != null);
    }
}
