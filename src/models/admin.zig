/// Admin model - backend job queue.
const std = @import("std");

pub const JobStatus = enum {
    queued,
    running,
    done,
    @"error",
    deferred,

    pub fn toString(self: JobStatus) []const u8 {
        return switch (self) {
            .queued => "queued",
            .running => "running",
            .done => "done",
            .@"error" => "error",
            .deferred => "deferred",
        };
    }

    pub fn fromString(s: []const u8) ?JobStatus {
        if (std.mem.eql(u8, s, "queued")) return .queued;
        if (std.mem.eql(u8, s, "running")) return .running;
        if (std.mem.eql(u8, s, "done")) return .done;
        if (std.mem.eql(u8, s, "error")) return .@"error";
        if (std.mem.eql(u8, s, "deferred")) return .deferred;
        return null;
    }
};

pub const Admin = struct {
    job: ?i32 = null,
    entered: ?[]const u8 = null,
    started: ?[]const u8 = null,
    finished: ?[]const u8 = null,
    device: ?[]const u8 = null,
    port: ?[]const u8 = null,
    action: ?[]const u8 = null,
    subaction: ?[]const u8 = null,
    status: ?[]const u8 = null,
    username: ?[]const u8 = null,
    userip: ?[]const u8 = null,
    log: ?[]const u8 = null,
    debug: ?bool = null,

    /// Check if this job is still pending (queued or deferred).
    pub fn isPending(self: Admin) bool {
        if (self.status) |s| {
            return std.mem.eql(u8, s, "queued") or std.mem.eql(u8, s, "deferred");
        }
        return false;
    }

    /// Check if this job has completed (done or error).
    pub fn isComplete(self: Admin) bool {
        if (self.status) |s| {
            return std.mem.eql(u8, s, "done") or std.mem.eql(u8, s, "error");
        }
        return false;
    }
};

// ==================== JobStatus Tests ====================

test "JobStatus.toString" {
    try std.testing.expectEqualStrings("queued", JobStatus.queued.toString());
    try std.testing.expectEqualStrings("running", JobStatus.running.toString());
    try std.testing.expectEqualStrings("done", JobStatus.done.toString());
    try std.testing.expectEqualStrings("error", JobStatus.@"error".toString());
    try std.testing.expectEqualStrings("deferred", JobStatus.deferred.toString());
}

test "JobStatus.fromString - valid" {
    try std.testing.expectEqual(JobStatus.queued, JobStatus.fromString("queued").?);
    try std.testing.expectEqual(JobStatus.running, JobStatus.fromString("running").?);
    try std.testing.expectEqual(JobStatus.done, JobStatus.fromString("done").?);
    try std.testing.expectEqual(JobStatus.@"error", JobStatus.fromString("error").?);
    try std.testing.expectEqual(JobStatus.deferred, JobStatus.fromString("deferred").?);
}

test "JobStatus.fromString - invalid" {
    try std.testing.expect(JobStatus.fromString("unknown") == null);
    try std.testing.expect(JobStatus.fromString("") == null);
    try std.testing.expect(JobStatus.fromString("QUEUED") == null);
}

// ==================== Admin Tests ====================

test "Admin - default optional fields" {
    const job = Admin{};
    try std.testing.expect(job.job == null);
    try std.testing.expect(job.entered == null);
    try std.testing.expect(job.device == null);
    try std.testing.expect(job.action == null);
    try std.testing.expect(job.status == null);
    try std.testing.expect(job.debug == null);
}

test "Admin - discover job construction" {
    const job = Admin{
        .job = 42,
        .device = "10.0.0.1",
        .action = "discover",
        .status = "queued",
        .username = "admin",
    };
    try std.testing.expectEqual(@as(i32, 42), job.job.?);
    try std.testing.expectEqualStrings("10.0.0.1", job.device.?);
    try std.testing.expectEqualStrings("discover", job.action.?);
    try std.testing.expectEqualStrings("queued", job.status.?);
}

test "Admin - port control job" {
    const job = Admin{
        .job = 43,
        .device = "10.0.0.1",
        .port = "GigabitEthernet0/1",
        .action = "portcontrol",
        .subaction = "down",
        .status = "queued",
    };
    try std.testing.expectEqualStrings("portcontrol", job.action.?);
    try std.testing.expectEqualStrings("down", job.subaction.?);
    try std.testing.expectEqualStrings("GigabitEthernet0/1", job.port.?);
}

test "Admin.isPending - queued" {
    const job = Admin{ .status = "queued" };
    try std.testing.expect(job.isPending());
    try std.testing.expect(!job.isComplete());
}

test "Admin.isPending - deferred" {
    const job = Admin{ .status = "deferred" };
    try std.testing.expect(job.isPending());
    try std.testing.expect(!job.isComplete());
}

test "Admin.isPending - running is not pending" {
    const job = Admin{ .status = "running" };
    try std.testing.expect(!job.isPending());
    try std.testing.expect(!job.isComplete());
}

test "Admin.isComplete - done" {
    const job = Admin{ .status = "done" };
    try std.testing.expect(!job.isPending());
    try std.testing.expect(job.isComplete());
}

test "Admin.isComplete - error" {
    const job = Admin{ .status = "error" };
    try std.testing.expect(!job.isPending());
    try std.testing.expect(job.isComplete());
}

test "Admin.isPending - null status" {
    const job = Admin{};
    try std.testing.expect(!job.isPending());
    try std.testing.expect(!job.isComplete());
}
