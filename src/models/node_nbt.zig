/// NodeNbt model - NetBIOS information.
pub const NodeNbt = struct {
    mac: []const u8,
    ip: ?[]const u8 = null,
    nbname: ?[]const u8 = null,
    domain: ?[]const u8 = null,
    server: ?bool = null,
    nbuser: ?[]const u8 = null,
    active: ?bool = null,
    time_first: ?[]const u8 = null,
    time_last: ?[]const u8 = null,
};
