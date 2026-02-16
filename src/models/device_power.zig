/// DevicePower model - power supply modules.
pub const DevicePower = struct {
    ip: []const u8,
    module: i32,
    power: ?i32 = null,
    status: ?[]const u8 = null,
};
