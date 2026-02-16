/// DeviceModule model - hardware modules (line cards, chassis).
pub const DeviceModule = struct {
    ip: []const u8,
    index: i32,
    description: ?[]const u8 = null,
    module_type: ?[]const u8 = null,
    parent: ?i32 = null,
    name: ?[]const u8 = null,
    class: ?[]const u8 = null,
    pos: ?i32 = null,
    hw_ver: ?[]const u8 = null,
    fw_ver: ?[]const u8 = null,
    sw_ver: ?[]const u8 = null,
    serial: ?[]const u8 = null,
    model: ?[]const u8 = null,
    fru: ?bool = null,
    creation: ?[]const u8 = null,
    last_discover: ?[]const u8 = null,
};
