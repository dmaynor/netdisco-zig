/// Netdisco configuration system.
/// Loads YAML config files and applies environment variable overrides.
const std = @import("std");

pub const NetdiscoConfig = struct {
    // General
    log_level: []const u8 = "warning",

    // Database
    db_name: []const u8 = "netdisco",
    db_host: []const u8 = "localhost",
    db_user: []const u8 = "netdisco",
    db_pass: []const u8 = "",
    db_port: u16 = 5432,

    // Web
    no_auth: bool = false,
    suggest_guest: bool = false,
    web_home: []const u8 = "/inventory",
    web_port: u16 = 5000,
    branding_text: []const u8 = "Netdisco",
    navbar_autocomplete: bool = true,
    table_pagesize: u32 = 10,
    safe_password_store: bool = true,

    // SNMP
    snmp_ver: u8 = 3,
    snmp_timeout: u64 = 3_000_000,
    snmp_retries: u32 = 2,
    bulkwalk_off: bool = false,
    bulkwalk_repeaters: u32 = 20,

    // Discovery
    discover_neighbors: bool = true,
    discover_routed_neighbors: bool = true,
    discover_waps: bool = true,
    discover_phones: bool = false,
    discover_min_age: u64 = 0,

    // Macsuck / Arpnip
    macsuck_all_vlans: bool = false,
    macsuck_no_unnamed: bool = false,
    macsuck_bleed: bool = false,
    arpnip_min_age: u64 = 0,

    // Expiration (days)
    expire_devices: u32 = 60,
    expire_nodes: u32 = 90,
    expire_nodes_archive: u32 = 60,
    expire_jobs: u32 = 14,
    expire_userlog: u32 = 365,

    // Workers
    worker_count: u32 = 4,
    worker_timeout: u64 = 600,
    worker_sleep: u64 = 1,
    worker_max_deferrals: u32 = 10,

    // Port control
    portctl_nameonly: bool = false,
    portctl_native_vlan: bool = true,
    portctl_nowaps: bool = false,
    portctl_nophones: bool = false,
    portctl_uplinks: bool = false,

    // NetBIOS
    nbtstat_max_age: u32 = 7,
    nbtstat_response_timeout: u32 = 1,

    // Auth
    trust_remote_user: bool = false,
    api_token_lifetime: u64 = 3600,

    // Tracks which fields were heap-allocated by loadConfig so deinit can free them.
    _allocated_db_name: bool = false,
    _allocated_db_host: bool = false,
    _allocated_db_user: bool = false,
    _allocated_db_pass: bool = false,

    /// Build a PostgreSQL connection string.
    pub fn connectionString(self: NetdiscoConfig, buf: []u8) ![]const u8 {
        return std.fmt.bufPrint(buf, "postgres://{s}:{s}@{s}:{d}/{s}", .{
            self.db_user,
            self.db_pass,
            self.db_host,
            self.db_port,
            self.db_name,
        });
    }

    /// Free any heap-allocated fields that were set by loadConfig.
    pub fn deinit(self: *NetdiscoConfig, allocator: std.mem.Allocator) void {
        if (self._allocated_db_name) allocator.free(self.db_name);
        if (self._allocated_db_host) allocator.free(self.db_host);
        if (self._allocated_db_user) allocator.free(self.db_user);
        if (self._allocated_db_pass) allocator.free(self.db_pass);
        self.* = .{};
    }
};

/// Load configuration, applying environment variable overrides.
/// Caller must call deinit() on the returned config when done.
pub fn loadConfig(allocator: std.mem.Allocator) !NetdiscoConfig {
    var config = NetdiscoConfig{};

    // Apply environment variable overrides
    if (std.process.getEnvVarOwned(allocator, "NETDISCO_DB_NAME")) |val| {
        config.db_name = val;
        config._allocated_db_name = true;
    } else |_| {}

    if (std.process.getEnvVarOwned(allocator, "NETDISCO_DB_HOST")) |val| {
        config.db_host = val;
        config._allocated_db_host = true;
    } else |_| {}

    if (std.process.getEnvVarOwned(allocator, "NETDISCO_DB_USER")) |val| {
        config.db_user = val;
        config._allocated_db_user = true;
    } else |_| {}

    if (std.process.getEnvVarOwned(allocator, "NETDISCO_DB_PASS")) |val| {
        config.db_pass = val;
        config._allocated_db_pass = true;
    } else |_| {}

    return config;
}

// ==================== Default Config Tests ====================

test "default config - database" {
    const config = NetdiscoConfig{};
    try std.testing.expectEqualStrings("netdisco", config.db_name);
    try std.testing.expectEqualStrings("localhost", config.db_host);
    try std.testing.expectEqualStrings("netdisco", config.db_user);
    try std.testing.expectEqualStrings("", config.db_pass);
    try std.testing.expectEqual(@as(u16, 5432), config.db_port);
}

test "default config - web" {
    const config = NetdiscoConfig{};
    try std.testing.expectEqualStrings("/inventory", config.web_home);
    try std.testing.expectEqual(@as(u16, 5000), config.web_port);
    try std.testing.expectEqualStrings("Netdisco", config.branding_text);
    try std.testing.expect(config.navbar_autocomplete);
    try std.testing.expectEqual(@as(u32, 10), config.table_pagesize);
    try std.testing.expect(!config.no_auth);
    try std.testing.expect(!config.suggest_guest);
    try std.testing.expect(config.safe_password_store);
}

test "default config - SNMP" {
    const config = NetdiscoConfig{};
    try std.testing.expectEqual(@as(u8, 3), config.snmp_ver);
    try std.testing.expectEqual(@as(u64, 3_000_000), config.snmp_timeout);
    try std.testing.expectEqual(@as(u32, 2), config.snmp_retries);
    try std.testing.expect(!config.bulkwalk_off);
    try std.testing.expectEqual(@as(u32, 20), config.bulkwalk_repeaters);
}

test "default config - discovery" {
    const config = NetdiscoConfig{};
    try std.testing.expect(config.discover_neighbors);
    try std.testing.expect(config.discover_routed_neighbors);
    try std.testing.expect(config.discover_waps);
    try std.testing.expect(!config.discover_phones);
    try std.testing.expectEqual(@as(u64, 0), config.discover_min_age);
}

test "default config - macsuck" {
    const config = NetdiscoConfig{};
    try std.testing.expect(!config.macsuck_all_vlans);
    try std.testing.expect(!config.macsuck_no_unnamed);
    try std.testing.expect(!config.macsuck_bleed);
}

test "default config - expiration" {
    const config = NetdiscoConfig{};
    try std.testing.expectEqual(@as(u32, 60), config.expire_devices);
    try std.testing.expectEqual(@as(u32, 90), config.expire_nodes);
    try std.testing.expectEqual(@as(u32, 60), config.expire_nodes_archive);
    try std.testing.expectEqual(@as(u32, 14), config.expire_jobs);
    try std.testing.expectEqual(@as(u32, 365), config.expire_userlog);
}

test "default config - workers" {
    const config = NetdiscoConfig{};
    try std.testing.expectEqual(@as(u32, 4), config.worker_count);
    try std.testing.expectEqual(@as(u64, 600), config.worker_timeout);
    try std.testing.expectEqual(@as(u64, 1), config.worker_sleep);
    try std.testing.expectEqual(@as(u32, 10), config.worker_max_deferrals);
}

test "default config - port control" {
    const config = NetdiscoConfig{};
    try std.testing.expect(!config.portctl_nameonly);
    try std.testing.expect(config.portctl_native_vlan);
    try std.testing.expect(!config.portctl_nowaps);
    try std.testing.expect(!config.portctl_nophones);
    try std.testing.expect(!config.portctl_uplinks);
}

test "default config - auth" {
    const config = NetdiscoConfig{};
    try std.testing.expect(!config.trust_remote_user);
    try std.testing.expectEqual(@as(u64, 3600), config.api_token_lifetime);
}

test "default config - netbios" {
    const config = NetdiscoConfig{};
    try std.testing.expectEqual(@as(u32, 7), config.nbtstat_max_age);
    try std.testing.expectEqual(@as(u32, 1), config.nbtstat_response_timeout);
}

test "default config - log level" {
    const config = NetdiscoConfig{};
    try std.testing.expectEqualStrings("warning", config.log_level);
}

// ==================== Connection String Tests ====================

test "connectionString - default config" {
    const config = NetdiscoConfig{};
    var buf: [256]u8 = undefined;
    const result = try config.connectionString(&buf);
    try std.testing.expectEqualStrings("postgres://netdisco:@localhost:5432/netdisco", result);
}

test "connectionString - custom config" {
    const config = NetdiscoConfig{
        .db_name = "prod_db",
        .db_host = "db.example.com",
        .db_user = "admin",
        .db_pass = "s3cret",
        .db_port = 5433,
    };
    var buf: [256]u8 = undefined;
    const result = try config.connectionString(&buf);
    try std.testing.expectEqualStrings("postgres://admin:s3cret@db.example.com:5433/prod_db", result);
}

test "connectionString - IP address host" {
    const config = NetdiscoConfig{
        .db_host = "10.0.0.1",
        .db_pass = "mypass",
    };
    var buf: [256]u8 = undefined;
    const result = try config.connectionString(&buf);
    try std.testing.expect(std.mem.indexOf(u8, result, "10.0.0.1") != null);
    try std.testing.expect(std.mem.indexOf(u8, result, "mypass") != null);
}

// ==================== Config Override Tests ====================

test "config - custom values override defaults" {
    const config = NetdiscoConfig{
        .db_name = "custom_db",
        .db_host = "custom-host",
        .snmp_ver = 2,
        .no_auth = true,
        .expire_devices = 30,
    };
    try std.testing.expectEqualStrings("custom_db", config.db_name);
    try std.testing.expectEqualStrings("custom-host", config.db_host);
    try std.testing.expectEqual(@as(u8, 2), config.snmp_ver);
    try std.testing.expect(config.no_auth);
    try std.testing.expectEqual(@as(u32, 30), config.expire_devices);
    // Other fields still at defaults
    try std.testing.expectEqualStrings("netdisco", config.db_user);
    try std.testing.expectEqual(@as(u16, 5432), config.db_port);
}

// ==================== loadConfig Tests ====================

test "loadConfig - returns defaults when no env vars set" {
    const config = try loadConfig(std.testing.allocator);
    try std.testing.expectEqualStrings("netdisco", config.db_name);
    try std.testing.expectEqualStrings("localhost", config.db_host);
}

// ==================== Expiration Sanity Tests ====================

test "expire values are positive" {
    const config = NetdiscoConfig{};
    try std.testing.expect(config.expire_devices > 0);
    try std.testing.expect(config.expire_nodes > 0);
    try std.testing.expect(config.expire_nodes_archive > 0);
    try std.testing.expect(config.expire_jobs > 0);
    try std.testing.expect(config.expire_userlog > 0);
}

test "expire nodes > expire jobs" {
    const config = NetdiscoConfig{};
    try std.testing.expect(config.expire_nodes > config.expire_jobs);
}

test "worker timeout is reasonable" {
    const config = NetdiscoConfig{};
    try std.testing.expect(config.worker_timeout >= 60);
    try std.testing.expect(config.worker_timeout <= 3600);
}
