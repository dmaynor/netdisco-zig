/// Backend daemon module - job processing and scheduling.
const std = @import("std");
const config_mod = @import("../config/config.zig");
const worker = @import("../worker/worker.zig");

/// Known backend actions.
pub const known_actions = [_][]const u8{
    "discover",
    "discoverall",
    "macsuck",
    "macwalk",
    "arpnip",
    "arpwalk",
    "nbtstat",
    "expire",
    "portcontrol",
    "portvlan",
};

/// Port control subactions.
pub const port_control_subactions = [_][]const u8{
    "up",
    "down",
    "bounce",
    "name",
    "vlan",
    "power",
};

/// Backend daemon state.
pub const Backend = struct {
    allocator: std.mem.Allocator,
    config: config_mod.NetdiscoConfig,
    running: bool = false,

    pub fn init(allocator: std.mem.Allocator, config: config_mod.NetdiscoConfig) Backend {
        return .{
            .allocator = allocator,
            .config = config,
        };
    }

    /// Start the backend daemon.
    pub fn start(self: *Backend) !void {
        self.running = true;
        std.log.info("Starting Netdisco backend daemon", .{});
        std.log.info("Worker count: {d}", .{self.config.worker_count});
        std.log.info("Worker timeout: {d}s", .{self.config.worker_timeout});

        // Main loop would process jobs from the queue
        while (self.running) {
            std.time.sleep(self.config.worker_sleep * std.time.ns_per_s);
            break; // Exit for now (placeholder)
        }
    }

    /// Stop the backend daemon.
    pub fn stop(self: *Backend) void {
        self.running = false;
        std.log.info("Backend daemon stopping", .{});
    }

    /// Dispatch a job to the appropriate worker.
    pub fn dispatchJob(self: *Backend, action: []const u8, device: ?[]const u8) ![]const u8 {
        _ = self;
        if (std.mem.eql(u8, action, "discover")) {
            return worker.discover(device);
        } else if (std.mem.eql(u8, action, "discoverall")) {
            return worker.discoverAll();
        } else if (std.mem.eql(u8, action, "macsuck")) {
            return worker.macsuck(device);
        } else if (std.mem.eql(u8, action, "macwalk")) {
            return worker.macwalk();
        } else if (std.mem.eql(u8, action, "arpnip")) {
            return worker.arpnip(device);
        } else if (std.mem.eql(u8, action, "arpwalk")) {
            return worker.arpwalk();
        } else if (std.mem.eql(u8, action, "nbtstat")) {
            return worker.nbtstat(device);
        } else if (std.mem.eql(u8, action, "expire")) {
            return worker.expire();
        } else if (std.mem.eql(u8, action, "portcontrol")) {
            return worker.portControl(device, null, "");
        } else if (std.mem.eql(u8, action, "portvlan")) {
            return worker.portControl(device, null, "vlan");
        }
        return "Unknown action";
    }

    /// Check if an action is a known valid action.
    pub fn isKnownAction(action: []const u8) bool {
        for (known_actions) |known| {
            if (std.mem.eql(u8, action, known)) return true;
        }
        return false;
    }

    /// Check if a subaction is valid for port control.
    pub fn isValidPortControlSubaction(subaction: []const u8) bool {
        for (port_control_subactions) |valid| {
            if (std.mem.eql(u8, subaction, valid)) return true;
        }
        return false;
    }
};

// ==================== Backend Tests ====================

test "Backend.init" {
    const config = config_mod.NetdiscoConfig{};
    const backend = Backend.init(std.testing.allocator, config);
    try std.testing.expect(!backend.running);
}

test "Backend.stop" {
    const config = config_mod.NetdiscoConfig{};
    var backend = Backend.init(std.testing.allocator, config);
    backend.running = true;
    try std.testing.expect(backend.running);
    backend.stop();
    try std.testing.expect(!backend.running);
}

// ==================== Job Dispatch Tests ====================

test "Backend.dispatchJob - discover with device" {
    const config = config_mod.NetdiscoConfig{};
    var backend = Backend.init(std.testing.allocator, config);
    const result = try backend.dispatchJob("discover", "10.0.0.1");
    try std.testing.expectEqualStrings("Discovery complete", result);
}

test "Backend.dispatchJob - discover without device" {
    const config = config_mod.NetdiscoConfig{};
    var backend = Backend.init(std.testing.allocator, config);
    const result = try backend.dispatchJob("discover", null);
    try std.testing.expect(std.mem.indexOf(u8, result, "requires") != null);
}

test "Backend.dispatchJob - discoverall" {
    const config = config_mod.NetdiscoConfig{};
    var backend = Backend.init(std.testing.allocator, config);
    const result = try backend.dispatchJob("discoverall", null);
    try std.testing.expectEqualStrings("DiscoverAll complete", result);
}

test "Backend.dispatchJob - macsuck with device" {
    const config = config_mod.NetdiscoConfig{};
    var backend = Backend.init(std.testing.allocator, config);
    const result = try backend.dispatchJob("macsuck", "10.0.0.1");
    try std.testing.expectEqualStrings("Macsuck complete", result);
}

test "Backend.dispatchJob - macwalk" {
    const config = config_mod.NetdiscoConfig{};
    var backend = Backend.init(std.testing.allocator, config);
    const result = try backend.dispatchJob("macwalk", null);
    try std.testing.expectEqualStrings("Macwalk complete", result);
}

test "Backend.dispatchJob - arpnip with device" {
    const config = config_mod.NetdiscoConfig{};
    var backend = Backend.init(std.testing.allocator, config);
    const result = try backend.dispatchJob("arpnip", "10.0.0.1");
    try std.testing.expectEqualStrings("Arpnip complete", result);
}

test "Backend.dispatchJob - arpwalk" {
    const config = config_mod.NetdiscoConfig{};
    var backend = Backend.init(std.testing.allocator, config);
    const result = try backend.dispatchJob("arpwalk", null);
    try std.testing.expectEqualStrings("Arpwalk complete", result);
}

test "Backend.dispatchJob - expire" {
    const config = config_mod.NetdiscoConfig{};
    var backend = Backend.init(std.testing.allocator, config);
    const result = try backend.dispatchJob("expire", null);
    try std.testing.expectEqualStrings("Expiration complete", result);
}

test "Backend.dispatchJob - unknown action" {
    const config = config_mod.NetdiscoConfig{};
    var backend = Backend.init(std.testing.allocator, config);
    const result = try backend.dispatchJob("invalid_action", null);
    try std.testing.expectEqualStrings("Unknown action", result);
}

// ==================== Known Action Tests ====================

test "Backend.isKnownAction - discover" {
    try std.testing.expect(Backend.isKnownAction("discover"));
}

test "Backend.isKnownAction - discoverall" {
    try std.testing.expect(Backend.isKnownAction("discoverall"));
}

test "Backend.isKnownAction - macsuck" {
    try std.testing.expect(Backend.isKnownAction("macsuck"));
}

test "Backend.isKnownAction - expire" {
    try std.testing.expect(Backend.isKnownAction("expire"));
}

test "Backend.isKnownAction - portcontrol" {
    try std.testing.expect(Backend.isKnownAction("portcontrol"));
}

test "Backend.isKnownAction - portvlan" {
    try std.testing.expect(Backend.isKnownAction("portvlan"));
}

test "Backend.isKnownAction - invalid" {
    try std.testing.expect(!Backend.isKnownAction("invalid"));
    try std.testing.expect(!Backend.isKnownAction(""));
    try std.testing.expect(!Backend.isKnownAction("DISCOVER"));
}

test "Backend.isKnownAction - all known" {
    for (known_actions) |action| {
        try std.testing.expect(Backend.isKnownAction(action));
    }
}

// ==================== Port Control Subaction Tests ====================

test "Backend.isValidPortControlSubaction - up" {
    try std.testing.expect(Backend.isValidPortControlSubaction("up"));
}

test "Backend.isValidPortControlSubaction - down" {
    try std.testing.expect(Backend.isValidPortControlSubaction("down"));
}

test "Backend.isValidPortControlSubaction - bounce" {
    try std.testing.expect(Backend.isValidPortControlSubaction("bounce"));
}

test "Backend.isValidPortControlSubaction - name" {
    try std.testing.expect(Backend.isValidPortControlSubaction("name"));
}

test "Backend.isValidPortControlSubaction - vlan" {
    try std.testing.expect(Backend.isValidPortControlSubaction("vlan"));
}

test "Backend.isValidPortControlSubaction - power" {
    try std.testing.expect(Backend.isValidPortControlSubaction("power"));
}

test "Backend.isValidPortControlSubaction - invalid" {
    try std.testing.expect(!Backend.isValidPortControlSubaction("invalid"));
    try std.testing.expect(!Backend.isValidPortControlSubaction(""));
    try std.testing.expect(!Backend.isValidPortControlSubaction("UP"));
}

test "Backend.isValidPortControlSubaction - all valid" {
    for (port_control_subactions) |sub| {
        try std.testing.expect(Backend.isValidPortControlSubaction(sub));
    }
}

// ==================== Config Integration Tests ====================

test "Backend uses config values" {
    const config = config_mod.NetdiscoConfig{ .worker_count = 8, .worker_timeout = 300 };
    const backend = Backend.init(std.testing.allocator, config);
    try std.testing.expectEqual(@as(u32, 8), backend.config.worker_count);
    try std.testing.expectEqual(@as(u64, 300), backend.config.worker_timeout);
}

test "Backend default config readable" {
    const config = config_mod.NetdiscoConfig{};
    const backend = Backend.init(std.testing.allocator, config);
    try std.testing.expectEqual(@as(u32, 4), backend.config.worker_count);
    try std.testing.expectEqual(@as(u64, 600), backend.config.worker_timeout);
    try std.testing.expectEqual(@as(u64, 1), backend.config.worker_sleep);
}
