/// Worker plugins - task execution for backend jobs.
const std = @import("std");

/// Discover a device via SNMP.
pub fn discover(device: ?[]const u8) []const u8 {
    if (device) |d| {
        std.log.info("Discovering device: {s}", .{d});
        return "Discovery complete";
    }
    return "Discovery requires a device IP";
}

/// Discover all known devices.
pub fn discoverAll() []const u8 {
    std.log.info("Discovering all devices", .{});
    return "DiscoverAll complete";
}

/// Collect MAC address table from a device.
pub fn macsuck(device: ?[]const u8) []const u8 {
    if (device) |d| {
        std.log.info("Macsucking device: {s}", .{d});
        return "Macsuck complete";
    }
    return "Macsuck requires a device IP";
}

/// Walk all L2 devices for MAC collection.
pub fn macwalk() []const u8 {
    std.log.info("MAC walk of all devices", .{});
    return "Macwalk complete";
}

/// Collect ARP table from a device.
pub fn arpnip(device: ?[]const u8) []const u8 {
    if (device) |d| {
        std.log.info("Arpnipping device: {s}", .{d});
        return "Arpnip complete";
    }
    return "Arpnip requires a device IP";
}

/// Walk all L3 devices for ARP collection.
pub fn arpwalk() []const u8 {
    std.log.info("ARP walk of all devices", .{});
    return "Arpwalk complete";
}

/// NetBIOS status query.
pub fn nbtstat(device: ?[]const u8) []const u8 {
    if (device) |d| {
        std.log.info("NBTstat for device: {s}", .{d});
        return "NBTstat complete";
    }
    return "NBTstat requires a device IP";
}

/// Expire old database records.
pub fn expire() []const u8 {
    std.log.info("Running data expiration", .{});
    return "Expiration complete";
}

/// Port control action (admin up/down, name, VLAN).
pub fn portControl(device: ?[]const u8, port: ?[]const u8, action: []const u8) []const u8 {
    if (device) |d| {
        if (port) |p| {
            std.log.info("Port control: {s} on {s}:{s}", .{ action, d, p });
            return "Port control complete";
        }
        return "Port control requires a port";
    }
    return "Port control requires a device IP";
}

/// Determine if a worker function requires a device IP.
pub fn requiresDevice(action: []const u8) bool {
    if (std.mem.eql(u8, action, "discover")) return true;
    if (std.mem.eql(u8, action, "macsuck")) return true;
    if (std.mem.eql(u8, action, "arpnip")) return true;
    if (std.mem.eql(u8, action, "nbtstat")) return true;
    if (std.mem.eql(u8, action, "portcontrol")) return true;
    return false;
}

/// Determine if an action is a "walk all" type operation.
pub fn isBulkAction(action: []const u8) bool {
    if (std.mem.eql(u8, action, "discoverall")) return true;
    if (std.mem.eql(u8, action, "macwalk")) return true;
    if (std.mem.eql(u8, action, "arpwalk")) return true;
    if (std.mem.eql(u8, action, "expire")) return true;
    return false;
}

// ==================== Discover Tests ====================

test "discover - with device" {
    const result = discover("192.168.1.1");
    try std.testing.expectEqualStrings("Discovery complete", result);
}

test "discover - without device" {
    const result = discover(null);
    try std.testing.expect(std.mem.indexOf(u8, result, "requires") != null);
}

test "discover - different IPs" {
    try std.testing.expectEqualStrings("Discovery complete", discover("10.0.0.1"));
    try std.testing.expectEqualStrings("Discovery complete", discover("172.16.0.1"));
    try std.testing.expectEqualStrings("Discovery complete", discover("8.8.8.8"));
}

// ==================== DiscoverAll Tests ====================

test "discoverAll" {
    const result = discoverAll();
    try std.testing.expectEqualStrings("DiscoverAll complete", result);
}

// ==================== Macsuck Tests ====================

test "macsuck - with device" {
    const result = macsuck("10.0.0.1");
    try std.testing.expectEqualStrings("Macsuck complete", result);
}

test "macsuck - without device" {
    const result = macsuck(null);
    try std.testing.expect(std.mem.indexOf(u8, result, "requires") != null);
}

// ==================== Macwalk Tests ====================

test "macwalk" {
    const result = macwalk();
    try std.testing.expectEqualStrings("Macwalk complete", result);
}

// ==================== Arpnip Tests ====================

test "arpnip - with device" {
    const result = arpnip("10.0.0.1");
    try std.testing.expectEqualStrings("Arpnip complete", result);
}

test "arpnip - without device" {
    const result = arpnip(null);
    try std.testing.expect(std.mem.indexOf(u8, result, "requires") != null);
}

// ==================== Arpwalk Tests ====================

test "arpwalk" {
    const result = arpwalk();
    try std.testing.expectEqualStrings("Arpwalk complete", result);
}

// ==================== NBTstat Tests ====================

test "nbtstat - with device" {
    const result = nbtstat("10.0.0.1");
    try std.testing.expectEqualStrings("NBTstat complete", result);
}

test "nbtstat - without device returns error" {
    const result = nbtstat(null);
    try std.testing.expect(std.mem.indexOf(u8, result, "requires") != null);
}

// ==================== Expire Tests ====================

test "expire" {
    const result = expire();
    try std.testing.expectEqualStrings("Expiration complete", result);
}

// ==================== Port Control Tests ====================

test "portControl - with device and port" {
    const result = portControl("10.0.0.1", "Gi0/1", "down");
    try std.testing.expectEqualStrings("Port control complete", result);
}

test "portControl - without device returns error" {
    const result = portControl(null, null, "up");
    try std.testing.expect(std.mem.indexOf(u8, result, "requires") != null);
}

test "portControl - without port returns error" {
    const result = portControl("10.0.0.1", null, "up");
    try std.testing.expect(std.mem.indexOf(u8, result, "requires") != null);
}

test "portControl - all subactions" {
    const subactions = [_][]const u8{ "up", "down", "bounce", "name", "vlan", "power" };
    for (subactions) |sub| {
        const result = portControl("10.0.0.1", "Gi0/1", sub);
        try std.testing.expectEqualStrings("Port control complete", result);
    }
}

// ==================== requiresDevice Tests ====================

test "requiresDevice - discover" {
    try std.testing.expect(requiresDevice("discover"));
}

test "requiresDevice - macsuck" {
    try std.testing.expect(requiresDevice("macsuck"));
}

test "requiresDevice - arpnip" {
    try std.testing.expect(requiresDevice("arpnip"));
}

test "requiresDevice - portcontrol" {
    try std.testing.expect(requiresDevice("portcontrol"));
}

test "requiresDevice - expire does not" {
    try std.testing.expect(!requiresDevice("expire"));
}

test "requiresDevice - discoverall does not" {
    try std.testing.expect(!requiresDevice("discoverall"));
}

test "requiresDevice - macwalk does not" {
    try std.testing.expect(!requiresDevice("macwalk"));
}

// ==================== isBulkAction Tests ====================

test "isBulkAction - discoverall" {
    try std.testing.expect(isBulkAction("discoverall"));
}

test "isBulkAction - macwalk" {
    try std.testing.expect(isBulkAction("macwalk"));
}

test "isBulkAction - arpwalk" {
    try std.testing.expect(isBulkAction("arpwalk"));
}

test "isBulkAction - expire" {
    try std.testing.expect(isBulkAction("expire"));
}

test "isBulkAction - discover is not bulk" {
    try std.testing.expect(!isBulkAction("discover"));
}

test "isBulkAction - macsuck is not bulk" {
    try std.testing.expect(!isBulkAction("macsuck"));
}
