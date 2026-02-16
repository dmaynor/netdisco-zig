/// OUI (vendor MAC prefix) model.
pub const Oui = struct {
    oui: []const u8,
    company: ?[]const u8 = null,
};
