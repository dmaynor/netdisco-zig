/// Utility functions shared across the application.
const std = @import("std");

/// Format a MAC address into standard IEEE format (00:11:22:33:44:55).
pub fn formatMacIeee(mac: []const u8, buf: *[17]u8) []const u8 {
    // Extract hex digits from input
    var hex: [12]u8 = .{ '0', '0', '0', '0', '0', '0', '0', '0', '0', '0', '0', '0' };
    var idx: usize = 0;
    for (mac) |c| {
        if (idx >= 12) break;
        if (std.ascii.isHex(c)) {
            hex[idx] = std.ascii.toLower(c);
            idx += 1;
        }
    }

    // Format as xx:xx:xx:xx:xx:xx
    var pos: usize = 0;
    var i: usize = 0;
    while (i < 12) : (i += 2) {
        if (pos > 0) {
            buf[pos] = ':';
            pos += 1;
        }
        buf[pos] = hex[i];
        pos += 1;
        buf[pos] = hex[i + 1];
        pos += 1;
    }
    return buf[0..17];
}

/// Format uptime ticks (hundredths of a second) into human-readable string.
pub fn formatUptime(ticks: i64, buf: []u8) ![]const u8 {
    if (ticks < 0) {
        return std.fmt.bufPrint(buf, "00:00:00", .{});
    }
    const seconds: u64 = @intCast(@divFloor(ticks, 100));
    const days = seconds / 86400;
    const hours = (seconds % 86400) / 3600;
    const minutes = (seconds % 3600) / 60;
    const secs = seconds % 60;

    if (days > 365) {
        const years = days / 365;
        const remaining_days = days % 365;
        return std.fmt.bufPrint(buf, "{d} year(s) {d} day(s) {d:0>2}:{d:0>2}:{d:0>2}", .{
            years, remaining_days, hours, minutes, secs,
        });
    } else if (days > 0) {
        return std.fmt.bufPrint(buf, "{d} day(s) {d:0>2}:{d:0>2}:{d:0>2}", .{
            days, hours, minutes, secs,
        });
    } else {
        return std.fmt.bufPrint(buf, "{d:0>2}:{d:0>2}:{d:0>2}", .{
            hours, minutes, secs,
        });
    }
}

/// Check if an IP address is a private/RFC1918 address.
pub fn isPrivateIp(ip: []const u8) bool {
    if (std.mem.startsWith(u8, ip, "10.")) return true;
    if (std.mem.startsWith(u8, ip, "192.168.")) return true;
    if (std.mem.startsWith(u8, ip, "172.")) {
        // Check for 172.16-31.x.x range
        if (ip.len >= 6) {
            const dot_pos = std.mem.indexOfScalarPos(u8, ip, 4, '.') orelse return false;
            const second_octet_str = ip[4..dot_pos];
            const second_octet = std.fmt.parseInt(u8, second_octet_str, 10) catch return false;
            return second_octet >= 16 and second_octet <= 31;
        }
    }
    if (std.mem.startsWith(u8, ip, "127.")) return true;
    if (std.mem.startsWith(u8, ip, "169.254.")) return true; // Link-local
    return false;
}

/// Check if a device IP matches an ACL "only" list.
/// Returns true if ACL is empty (permit all) or IP is in the list.
pub fn aclMatchesOnly(ip: []const u8, only: []const []const u8) bool {
    if (only.len == 0) return true; // Empty only list = permit all
    for (only) |entry| {
        if (std.mem.eql(u8, entry, ip)) return true;
        if (std.mem.eql(u8, entry, "0.0.0.0/0")) return true;
        // Simple CIDR match: check if IP starts with network prefix
        if (std.mem.indexOf(u8, entry, "/") != null) {
            const slash_pos = std.mem.indexOf(u8, entry, "/").?;
            const network = entry[0..slash_pos];
            if (std.mem.startsWith(u8, ip, network)) return true;
        }
    }
    return false;
}

/// Check if a device IP matches an ACL "no" list.
/// Returns true if IP is in the deny list.
pub fn aclMatchesNo(ip: []const u8, no: []const []const u8) bool {
    for (no) |entry| {
        if (std.mem.eql(u8, entry, ip)) return true;
    }
    return false;
}

/// Combined permission check: IP must be in "only" list (or only is empty)
/// and NOT in the "no" list.
pub fn isPermitted(ip: []const u8, only: []const []const u8, no: []const []const u8) bool {
    if (aclMatchesNo(ip, no)) return false;
    return aclMatchesOnly(ip, only);
}

// ==================== formatMacIeee Tests ====================

test "formatMacIeee - bare hex" {
    var buf: [17]u8 = undefined;
    const result = formatMacIeee("001122334455", &buf);
    try std.testing.expectEqualStrings("00:11:22:33:44:55", result);
}

test "formatMacIeee - colon-separated" {
    var buf: [17]u8 = undefined;
    const result = formatMacIeee("00:11:22:33:44:55", &buf);
    try std.testing.expectEqualStrings("00:11:22:33:44:55", result);
}

test "formatMacIeee - dash-separated" {
    var buf: [17]u8 = undefined;
    const result = formatMacIeee("00-11-22-33-44-55", &buf);
    try std.testing.expectEqualStrings("00:11:22:33:44:55", result);
}

test "formatMacIeee - dot-separated (Cisco)" {
    var buf: [17]u8 = undefined;
    const result = formatMacIeee("0011.2233.4455", &buf);
    try std.testing.expectEqualStrings("00:11:22:33:44:55", result);
}

test "formatMacIeee - uppercase input" {
    var buf: [17]u8 = undefined;
    const result = formatMacIeee("AABBCCDDEEFF", &buf);
    try std.testing.expectEqualStrings("aa:bb:cc:dd:ee:ff", result);
}

test "formatMacIeee - mixed case" {
    var buf: [17]u8 = undefined;
    const result = formatMacIeee("aAbBcCdDeEfF", &buf);
    try std.testing.expectEqualStrings("aa:bb:cc:dd:ee:ff", result);
}

test "formatMacIeee - all zeros" {
    var buf: [17]u8 = undefined;
    const result = formatMacIeee("000000000000", &buf);
    try std.testing.expectEqualStrings("00:00:00:00:00:00", result);
}

test "formatMacIeee - all ff" {
    var buf: [17]u8 = undefined;
    const result = formatMacIeee("ffffffffffff", &buf);
    try std.testing.expectEqualStrings("ff:ff:ff:ff:ff:ff", result);
}

test "formatMacIeee - all FF uppercase" {
    var buf: [17]u8 = undefined;
    const result = formatMacIeee("FFFFFFFFFFFF", &buf);
    try std.testing.expectEqualStrings("ff:ff:ff:ff:ff:ff", result);
}

test "formatMacIeee - output length is always 17" {
    var buf: [17]u8 = undefined;
    const result = formatMacIeee("001122334455", &buf);
    try std.testing.expectEqual(@as(usize, 17), result.len);
}

// ==================== formatUptime Tests ====================

test "formatUptime - zero" {
    var buf: [128]u8 = undefined;
    const result = try formatUptime(0, &buf);
    try std.testing.expectEqualStrings("00:00:00", result);
}

test "formatUptime - one second" {
    var buf: [128]u8 = undefined;
    const result = try formatUptime(100, &buf);
    try std.testing.expectEqualStrings("00:00:01", result);
}

test "formatUptime - one minute" {
    var buf: [128]u8 = undefined;
    const result = try formatUptime(6000, &buf);
    try std.testing.expectEqualStrings("00:01:00", result);
}

test "formatUptime - one hour" {
    var buf: [128]u8 = undefined;
    const result = try formatUptime(360000, &buf);
    try std.testing.expectEqualStrings("01:00:00", result);
}

test "formatUptime - one day" {
    var buf: [128]u8 = undefined;
    const result = try formatUptime(8640000, &buf);
    try std.testing.expect(std.mem.indexOf(u8, result, "1 day(s)") != null);
}

test "formatUptime - multiple days" {
    var buf: [128]u8 = undefined;
    const result = try formatUptime(8640000 * 5, &buf);
    try std.testing.expect(std.mem.indexOf(u8, result, "5 day(s)") != null);
}

test "formatUptime - one year" {
    var buf: [128]u8 = undefined;
    const result = try formatUptime(8640000 * 366, &buf);
    try std.testing.expect(std.mem.indexOf(u8, result, "1 year(s)") != null);
}

test "formatUptime - multiple years" {
    var buf: [128]u8 = undefined;
    const result = try formatUptime(8640000 * 800, &buf);
    try std.testing.expect(std.mem.indexOf(u8, result, "2 year(s)") != null);
}

test "formatUptime - complex time" {
    var buf: [128]u8 = undefined;
    // 1 hour + 30 minutes + 45 seconds = 3600 + 1800 + 45 = 5445 seconds = 544500 ticks
    const result = try formatUptime(544500, &buf);
    try std.testing.expectEqualStrings("01:30:45", result);
}

// ==================== isPrivateIp Tests ====================

test "isPrivateIp - 10.0.0.0/8" {
    try std.testing.expect(isPrivateIp("10.0.0.1"));
    try std.testing.expect(isPrivateIp("10.255.255.255"));
}

test "isPrivateIp - 192.168.0.0/16" {
    try std.testing.expect(isPrivateIp("192.168.1.1"));
    try std.testing.expect(isPrivateIp("192.168.0.1"));
}

test "isPrivateIp - 172.16.0.0/12" {
    try std.testing.expect(isPrivateIp("172.16.0.1"));
    try std.testing.expect(isPrivateIp("172.31.255.255"));
}

test "isPrivateIp - 172.x outside range" {
    try std.testing.expect(!isPrivateIp("172.32.0.1"));
    try std.testing.expect(!isPrivateIp("172.15.0.1"));
}

test "isPrivateIp - loopback" {
    try std.testing.expect(isPrivateIp("127.0.0.1"));
    try std.testing.expect(isPrivateIp("127.0.1.1"));
}

test "isPrivateIp - link-local" {
    try std.testing.expect(isPrivateIp("169.254.1.1"));
    try std.testing.expect(isPrivateIp("169.254.0.1"));
}

test "isPrivateIp - public addresses" {
    try std.testing.expect(!isPrivateIp("8.8.8.8"));
    try std.testing.expect(!isPrivateIp("1.1.1.1"));
    try std.testing.expect(!isPrivateIp("52.95.110.1"));
    try std.testing.expect(!isPrivateIp("203.0.113.1"));
}

// ==================== ACL Tests ====================

test "aclMatchesOnly - empty list permits all" {
    const empty: []const []const u8 = &.{};
    try std.testing.expect(aclMatchesOnly("10.0.0.1", empty));
    try std.testing.expect(aclMatchesOnly("192.168.1.1", empty));
}

test "aclMatchesOnly - exact match" {
    const only: []const []const u8 = &.{"10.0.0.1"};
    try std.testing.expect(aclMatchesOnly("10.0.0.1", only));
    try std.testing.expect(!aclMatchesOnly("10.0.0.2", only));
}

test "aclMatchesOnly - wildcard permits all" {
    const only: []const []const u8 = &.{"0.0.0.0/0"};
    try std.testing.expect(aclMatchesOnly("10.0.0.1", only));
    try std.testing.expect(aclMatchesOnly("192.168.1.1", only));
}

test "aclMatchesOnly - multiple entries" {
    const only: []const []const u8 = &.{ "10.0.0.1", "10.0.0.2", "10.0.0.3" };
    try std.testing.expect(aclMatchesOnly("10.0.0.1", only));
    try std.testing.expect(aclMatchesOnly("10.0.0.3", only));
    try std.testing.expect(!aclMatchesOnly("10.0.0.4", only));
}

test "aclMatchesNo - empty list blocks nothing" {
    const empty: []const []const u8 = &.{};
    try std.testing.expect(!aclMatchesNo("10.0.0.1", empty));
}

test "aclMatchesNo - exact match" {
    const no: []const []const u8 = &.{"10.0.0.100"};
    try std.testing.expect(aclMatchesNo("10.0.0.100", no));
    try std.testing.expect(!aclMatchesNo("10.0.0.1", no));
}

test "isPermitted - empty both lists permits all" {
    const empty: []const []const u8 = &.{};
    try std.testing.expect(isPermitted("10.0.0.1", empty, empty));
}

test "isPermitted - in only, not in no" {
    const only: []const []const u8 = &.{"10.0.0.1"};
    const no: []const []const u8 = &.{};
    try std.testing.expect(isPermitted("10.0.0.1", only, no));
}

test "isPermitted - in only AND in no = denied" {
    const only: []const []const u8 = &.{"10.0.0.1"};
    const no: []const []const u8 = &.{"10.0.0.1"};
    try std.testing.expect(!isPermitted("10.0.0.1", only, no));
}

test "isPermitted - not in only = denied" {
    const only: []const []const u8 = &.{"10.0.0.1"};
    const no: []const []const u8 = &.{};
    try std.testing.expect(!isPermitted("10.0.0.2", only, no));
}

test "isPermitted - empty only, in no = denied" {
    const only: []const []const u8 = &.{};
    const no: []const []const u8 = &.{"10.0.0.1"};
    try std.testing.expect(!isPermitted("10.0.0.1", only, no));
    try std.testing.expect(isPermitted("10.0.0.2", only, no));
}
