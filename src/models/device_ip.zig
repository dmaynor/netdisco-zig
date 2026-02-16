/// DeviceIp model - IP addresses on device interfaces.
pub const DeviceIp = struct {
    ip: []const u8,
    alias: []const u8,
    subnet: ?[]const u8 = null,
    port: ?[]const u8 = null,
    dns: ?[]const u8 = null,
    creation: ?[]const u8 = null,
};
