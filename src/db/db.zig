/// Database access layer.
/// Provides connection management and query helpers for PostgreSQL.
const std = @import("std");
const models = @import("../models/models.zig");
const config_mod = @import("../config/config.zig");

/// Database connection state.
pub const Database = struct {
    allocator: std.mem.Allocator,
    config: config_mod.NetdiscoConfig,

    pub fn init(allocator: std.mem.Allocator, config: config_mod.NetdiscoConfig) Database {
        return .{
            .allocator = allocator,
            .config = config,
        };
    }

    /// Test database connectivity (placeholder - requires libpq or pg.zig).
    pub fn ping(self: *Database) !void {
        _ = self;
        std.log.info("Database ping (placeholder - needs pg.zig integration)", .{});
    }

    /// Run database migrations (placeholder).
    pub fn runMigrations(self: *Database) !void {
        _ = self;
        std.log.info("Running database migrations (placeholder)", .{});
    }

    /// Count devices in the database (placeholder).
    pub fn deviceCount(self: *Database) !i64 {
        _ = self;
        return 0;
    }

    /// Count active nodes (placeholder).
    pub fn nodeCount(self: *Database) !i64 {
        _ = self;
        return 0;
    }

    /// Count ports (placeholder).
    pub fn portCount(self: *Database) !i64 {
        _ = self;
        return 0;
    }

    /// Get the connection string for this database.
    pub fn getConnectionString(self: *Database, buf: []u8) ![]const u8 {
        return self.config.connectionString(buf);
    }
};

// ==================== Database Tests ====================

test "Database.init" {
    const config = config_mod.NetdiscoConfig{};
    const db = Database.init(std.testing.allocator, config);
    try std.testing.expectEqualStrings("netdisco", db.config.db_name);
    try std.testing.expectEqualStrings("localhost", db.config.db_host);
}

test "Database.init - custom config" {
    const config = config_mod.NetdiscoConfig{
        .db_name = "testdb",
        .db_host = "testhost",
        .db_user = "testuser",
        .db_pass = "testpass",
        .db_port = 5433,
    };
    const db = Database.init(std.testing.allocator, config);
    try std.testing.expectEqualStrings("testdb", db.config.db_name);
    try std.testing.expectEqualStrings("testhost", db.config.db_host);
    try std.testing.expectEqual(@as(u16, 5433), db.config.db_port);
}

test "Database placeholder counts return 0" {
    const config = config_mod.NetdiscoConfig{};
    var db = Database.init(std.testing.allocator, config);
    const devices = try db.deviceCount();
    const nodes = try db.nodeCount();
    const ports = try db.portCount();
    try std.testing.expectEqual(@as(i64, 0), devices);
    try std.testing.expectEqual(@as(i64, 0), nodes);
    try std.testing.expectEqual(@as(i64, 0), ports);
}

test "Database.getConnectionString" {
    const config = config_mod.NetdiscoConfig{};
    var db = Database.init(std.testing.allocator, config);
    var buf: [256]u8 = undefined;
    const conn_str = try db.getConnectionString(&buf);
    try std.testing.expect(std.mem.indexOf(u8, conn_str, "postgres://") != null);
    try std.testing.expect(std.mem.indexOf(u8, conn_str, "netdisco") != null);
}

test "Database.getConnectionString - custom" {
    const config = config_mod.NetdiscoConfig{
        .db_name = "custom_db",
        .db_host = "db.prod.com",
        .db_user = "admin",
        .db_pass = "secret123",
        .db_port = 5433,
    };
    var db = Database.init(std.testing.allocator, config);
    var buf: [256]u8 = undefined;
    const conn_str = try db.getConnectionString(&buf);
    try std.testing.expectEqualStrings("postgres://admin:secret123@db.prod.com:5433/custom_db", conn_str);
}
