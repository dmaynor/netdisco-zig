/// DevicePortLog model - port change history.
pub const DevicePortLog = struct {
    id: ?i32 = null,
    ip: ?[]const u8 = null,
    port: ?[]const u8 = null,
    reason: ?[]const u8 = null,
    log: ?[]const u8 = null,
    username: ?[]const u8 = null,
    userip: ?[]const u8 = null,
    action: ?[]const u8 = null,
    creation: ?[]const u8 = null,
};
