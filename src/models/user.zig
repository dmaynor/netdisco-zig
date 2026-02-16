/// User model - authentication and authorization.
const std = @import("std");

pub const User = struct {
    username: []const u8,
    password_hash: ?[]const u8 = null,
    creation: ?[]const u8 = null,
    last_on: ?[]const u8 = null,
    port_control: ?bool = null,
    ldap: ?bool = null,
    admin: ?bool = null,
    fullname: ?[]const u8 = null,
    note: ?[]const u8 = null,

    pub fn isAdmin(self: User) bool {
        return self.admin orelse false;
    }

    pub fn hasPortControl(self: User) bool {
        return self.port_control orelse false;
    }
};

// ==================== isAdmin Tests ====================

test "User.isAdmin - true" {
    const user = User{ .username = "admin", .admin = true };
    try std.testing.expect(user.isAdmin());
}

test "User.isAdmin - false" {
    const user = User{ .username = "viewer", .admin = false };
    try std.testing.expect(!user.isAdmin());
}

test "User.isAdmin - null defaults to false" {
    const user = User{ .username = "newuser" };
    try std.testing.expect(!user.isAdmin());
}

// ==================== hasPortControl Tests ====================

test "User.hasPortControl - true" {
    const user = User{ .username = "ops", .port_control = true };
    try std.testing.expect(user.hasPortControl());
}

test "User.hasPortControl - false" {
    const user = User{ .username = "viewer", .port_control = false };
    try std.testing.expect(!user.hasPortControl());
}

test "User.hasPortControl - null defaults to false" {
    const user = User{ .username = "newuser" };
    try std.testing.expect(!user.hasPortControl());
}

// ==================== Struct Construction Tests ====================

test "User - default optional fields are null" {
    const user = User{ .username = "testuser" };
    try std.testing.expect(user.password_hash == null);
    try std.testing.expect(user.creation == null);
    try std.testing.expect(user.last_on == null);
    try std.testing.expect(user.port_control == null);
    try std.testing.expect(user.ldap == null);
    try std.testing.expect(user.admin == null);
    try std.testing.expect(user.fullname == null);
    try std.testing.expect(user.note == null);
}

test "User - full construction" {
    const user = User{
        .username = "admin",
        .password_hash = "hashed_password",
        .creation = "2024-01-01",
        .last_on = "2024-06-15",
        .port_control = true,
        .ldap = false,
        .admin = true,
        .fullname = "Network Admin",
        .note = "Primary admin account",
    };
    try std.testing.expectEqualStrings("admin", user.username);
    try std.testing.expectEqualStrings("hashed_password", user.password_hash.?);
    try std.testing.expect(user.isAdmin());
    try std.testing.expect(user.hasPortControl());
    try std.testing.expect(!user.ldap.?);
    try std.testing.expectEqualStrings("Network Admin", user.fullname.?);
}

test "User - admin without port control" {
    const user = User{ .username = "readonly_admin", .admin = true, .port_control = false };
    try std.testing.expect(user.isAdmin());
    try std.testing.expect(!user.hasPortControl());
}

test "User - port control without admin" {
    const user = User{ .username = "ops_user", .admin = false, .port_control = true };
    try std.testing.expect(!user.isAdmin());
    try std.testing.expect(user.hasPortControl());
}
