/// NodeIp model - IP to MAC mappings from ARP/NDP.
pub const NodeIp = struct {
    mac: []const u8,
    ip: []const u8,
    active: ?bool = null,
    time_first: ?[]const u8 = null,
    time_last: ?[]const u8 = null,
    dns: ?[]const u8 = null,
};
