/// DevicePortPower model - PoE status per port.
pub const DevicePortPower = struct {
    ip: []const u8,
    port: []const u8,
    module: ?i32 = null,
    admin: ?[]const u8 = null,
    status: ?[]const u8 = null,
    class: ?[]const u8 = null,
    power: ?i32 = null,
};
