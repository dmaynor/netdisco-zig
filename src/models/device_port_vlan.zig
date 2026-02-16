/// DevicePortVlan model - VLAN membership per port.
pub const DevicePortVlan = struct {
    ip: []const u8,
    port: []const u8,
    vlan: i32,
    native: bool = false,
    creation: ?[]const u8 = null,
    last_discover: ?[]const u8 = null,
    vlantype: ?[]const u8 = null,
};
