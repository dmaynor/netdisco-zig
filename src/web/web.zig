/// Web server module - HTTP server using std.http.Server.
const std = @import("std");
const models = @import("../models/models.zig");
const config_mod = @import("../config/config.zig");

/// HTTP request handler dispatch.
pub const Router = struct {
    allocator: std.mem.Allocator,
    config: config_mod.NetdiscoConfig,

    pub fn init(allocator: std.mem.Allocator, config: config_mod.NetdiscoConfig) Router {
        return .{
            .allocator = allocator,
            .config = config,
        };
    }

    /// Route a request to the appropriate handler.
    pub fn handleRequest(self: *Router, path: []const u8) ![]const u8 {
        if (std.mem.eql(u8, path, "/")) {
            return self.handleRedirect();
        } else if (std.mem.eql(u8, path, "/inventory")) {
            return self.handleInventory();
        } else if (std.mem.startsWith(u8, path, "/api/v1/")) {
            return self.handleApi(path[8..]);
        } else if (std.mem.startsWith(u8, path, "/device/")) {
            return self.handleDevice(path[8..]);
        } else if (std.mem.startsWith(u8, path, "/search/")) {
            return self.handleSearch(path[8..]);
        } else if (std.mem.eql(u8, path, "/admin/jobqueue")) {
            return self.handleJobQueue();
        } else if (std.mem.eql(u8, path, "/login")) {
            return self.handleLogin();
        } else if (std.mem.eql(u8, path, "/logout")) {
            return self.handleLogout();
        }
        return "{\"error\": \"Not found\"}";
    }

    fn handleRedirect(self: *Router) ![]const u8 {
        _ = self;
        return "{\"redirect\": \"/inventory\"}";
    }

    fn handleInventory(self: *Router) ![]const u8 {
        _ = self;
        return "{\"page\": \"inventory\", \"devices\": [], \"statistics\": {}}";
    }

    fn handleApi(self: *Router, path: []const u8) ![]const u8 {
        _ = self;
        if (std.mem.eql(u8, path, "object/device")) {
            return "{\"api\": \"v1\", \"resource\": \"device\", \"result\": []}";
        } else if (std.mem.startsWith(u8, path, "object/device/")) {
            return "{\"api\": \"v1\", \"resource\": \"device\", \"result\": {}}";
        } else if (std.mem.eql(u8, path, "search/node")) {
            return "{\"api\": \"v1\", \"resource\": \"node\", \"result\": []}";
        } else if (std.mem.eql(u8, path, "queue")) {
            return "{\"api\": \"v1\", \"resource\": \"queue\", \"result\": []}";
        }
        return "{\"api\": \"v1\", \"error\": \"Unknown endpoint\"}";
    }

    fn handleDevice(self: *Router, ip: []const u8) ![]const u8 {
        _ = self;
        _ = ip;
        return "{\"device\": {}}";
    }

    fn handleSearch(self: *Router, search_type: []const u8) ![]const u8 {
        _ = self;
        _ = search_type;
        return "{\"results\": []}";
    }

    fn handleJobQueue(self: *Router) ![]const u8 {
        _ = self;
        return "{\"jobs\": []}";
    }

    fn handleLogin(self: *Router) ![]const u8 {
        _ = self;
        return "{\"page\": \"login\"}";
    }

    fn handleLogout(self: *Router) ![]const u8 {
        _ = self;
        return "{\"redirect\": \"/login\"}";
    }

    /// Determine if a search query looks like a MAC address.
    pub fn isMacSearch(query: []const u8) bool {
        // Contains : or - separators typical of MAC addresses
        var hex_count: usize = 0;
        var sep_count: usize = 0;
        for (query) |c| {
            if (std.ascii.isHex(c)) hex_count += 1;
            if (c == ':' or c == '-' or c == '.') sep_count += 1;
        }
        // MAC if we have 12+ hex digits with separators, or exactly 12 hex digits
        return (hex_count >= 12 and sep_count >= 2) or (hex_count == 12 and sep_count == 0);
    }

    /// Determine if a search query looks like an IP address.
    pub fn isIpSearch(query: []const u8) bool {
        var dot_count: usize = 0;
        var digit_count: usize = 0;
        for (query) |c| {
            if (c == '.') dot_count += 1;
            if (std.ascii.isDigit(c)) digit_count += 1;
        }
        return dot_count == 3 and digit_count >= 4;
    }
};

/// Start the HTTP server.
pub fn startServer(allocator: std.mem.Allocator, config: config_mod.NetdiscoConfig) !void {
    _ = allocator;
    const port = config.web_port;
    std.log.info("Starting Netdisco web server on port {d}", .{port});
    std.log.info("Web server placeholder - use Zig HTTP server implementation", .{});
}

// ==================== Router Tests ====================

test "Router.init" {
    const config = config_mod.NetdiscoConfig{};
    _ = Router.init(std.testing.allocator, config);
}

test "Router - index returns redirect" {
    const config = config_mod.NetdiscoConfig{};
    var router = Router.init(std.testing.allocator, config);
    const result = try router.handleRequest("/");
    try std.testing.expect(std.mem.indexOf(u8, result, "redirect") != null);
}

test "Router - inventory page" {
    const config = config_mod.NetdiscoConfig{};
    var router = Router.init(std.testing.allocator, config);
    const result = try router.handleRequest("/inventory");
    try std.testing.expect(std.mem.indexOf(u8, result, "inventory") != null);
    try std.testing.expect(std.mem.indexOf(u8, result, "devices") != null);
}

test "Router - API device list" {
    const config = config_mod.NetdiscoConfig{};
    var router = Router.init(std.testing.allocator, config);
    const result = try router.handleRequest("/api/v1/object/device");
    try std.testing.expect(std.mem.indexOf(u8, result, "device") != null);
}

test "Router - API search node" {
    const config = config_mod.NetdiscoConfig{};
    var router = Router.init(std.testing.allocator, config);
    const result = try router.handleRequest("/api/v1/search/node");
    try std.testing.expect(std.mem.indexOf(u8, result, "node") != null);
}

test "Router - API queue" {
    const config = config_mod.NetdiscoConfig{};
    var router = Router.init(std.testing.allocator, config);
    const result = try router.handleRequest("/api/v1/queue");
    try std.testing.expect(std.mem.indexOf(u8, result, "queue") != null);
}

test "Router - login page" {
    const config = config_mod.NetdiscoConfig{};
    var router = Router.init(std.testing.allocator, config);
    const result = try router.handleRequest("/login");
    try std.testing.expect(std.mem.indexOf(u8, result, "login") != null);
}

test "Router - logout redirects to login" {
    const config = config_mod.NetdiscoConfig{};
    var router = Router.init(std.testing.allocator, config);
    const result = try router.handleRequest("/logout");
    try std.testing.expect(std.mem.indexOf(u8, result, "login") != null);
}

test "Router - device page" {
    const config = config_mod.NetdiscoConfig{};
    var router = Router.init(std.testing.allocator, config);
    const result = try router.handleRequest("/device/10.0.0.1");
    try std.testing.expect(result.len > 0);
}

test "Router - search page" {
    const config = config_mod.NetdiscoConfig{};
    var router = Router.init(std.testing.allocator, config);
    const result = try router.handleRequest("/search/node");
    try std.testing.expect(std.mem.indexOf(u8, result, "results") != null);
}

test "Router - job queue page" {
    const config = config_mod.NetdiscoConfig{};
    var router = Router.init(std.testing.allocator, config);
    const result = try router.handleRequest("/admin/jobqueue");
    try std.testing.expect(std.mem.indexOf(u8, result, "jobs") != null);
}

test "Router - not found" {
    const config = config_mod.NetdiscoConfig{};
    var router = Router.init(std.testing.allocator, config);
    const result = try router.handleRequest("/nonexistent");
    try std.testing.expect(std.mem.indexOf(u8, result, "error") != null);
    try std.testing.expect(std.mem.indexOf(u8, result, "Not found") != null);
}

test "Router - API unknown endpoint" {
    const config = config_mod.NetdiscoConfig{};
    var router = Router.init(std.testing.allocator, config);
    const result = try router.handleRequest("/api/v1/unknown");
    try std.testing.expect(std.mem.indexOf(u8, result, "Unknown endpoint") != null);
}

// ==================== Search Type Detection Tests ====================

test "isMacSearch - colon-separated MAC" {
    try std.testing.expect(Router.isMacSearch("00:11:22:33:44:55"));
}

test "isMacSearch - dash-separated MAC" {
    try std.testing.expect(Router.isMacSearch("00-11-22-33-44-55"));
}

test "isMacSearch - bare hex MAC" {
    try std.testing.expect(Router.isMacSearch("001122334455"));
}

test "isMacSearch - not MAC (too short)" {
    try std.testing.expect(!Router.isMacSearch("00:11:22"));
}

test "isMacSearch - not MAC (IP address)" {
    try std.testing.expect(!Router.isMacSearch("192.168.1.1"));
}

test "isIpSearch - valid IPv4" {
    try std.testing.expect(Router.isIpSearch("192.168.1.1"));
    try std.testing.expect(Router.isIpSearch("10.0.0.1"));
}

test "isIpSearch - not IP (hostname)" {
    try std.testing.expect(!Router.isIpSearch("switch.example.com"));
}

test "isIpSearch - not IP (MAC)" {
    try std.testing.expect(!Router.isIpSearch("00:11:22:33:44:55"));
}
