/// DeviceVlan model - VLANs known to a device.
pub const DeviceVlan = struct {
    ip: []const u8,
    vlan: i32,
    description: ?[]const u8 = null,
    creation: ?[]const u8 = null,
    last_discover: ?[]const u8 = null,
};
