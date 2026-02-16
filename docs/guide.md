# Netdisco-Zig Documentation

Comprehensive guide to installing, configuring, and operating Netdisco-Zig.

## Table of Contents

- [Installation](#installation)
- [Configuration](#configuration)
- [Database Setup](#database-setup)
- [Operating Modes](#operating-modes)
- [Web Server](#web-server)
- [Backend Daemon](#backend-daemon)
- [REST API](#rest-api)
- [SNMP Discovery](#snmp-discovery)
- [Authentication & Authorization](#authentication--authorization)
- [Job Queue](#job-queue)
- [Port Control](#port-control)
- [Development Guide](#development-guide)
- [Troubleshooting](#troubleshooting)

---

## Installation

### Prerequisites

| Requirement | Version | Purpose |
|-------------|---------|---------|
| Zig | 0.15+ | Compiler (no separate build system needed) |
| PostgreSQL | 13+ | Database backend |
| SNMP | v1/v2c/v3 | Device polling |

### Building from Source

```bash
git clone https://github.com/dmaynor/netdisco-zig.git
cd netdisco-zig

# Debug build
zig build

# Release build (optimized)
zig build -Doptimize=ReleaseFast

# The binary is at zig-out/bin/netdisco_zig
ls -la zig-out/bin/netdisco_zig
```

The Zig compiler produces a **single static binary** with no runtime dependencies. You can copy it anywhere and run it directly.

### Verifying the Installation

```bash
# Show version and help
./zig-out/bin/netdisco_zig

# Run the full test suite (247 tests)
zig build test

# Run tests with verbose output
zig test src/root.zig
```

---

## Configuration

### Configuration Struct

Netdisco-Zig uses a compile-time-verified configuration struct with sensible defaults. No config file is required — the application runs with defaults out of the box.

### Default Settings

```
Database:     netdisco:@localhost:5432/netdisco
Web Port:     5000
SNMP Version: 3
SNMP Timeout: 3 seconds (3,000,000 μs)
SNMP Retries: 2
Workers:      4 (600s timeout, 1s sleep)
Log Level:    warning
```

### Environment Variable Overrides

Override any database setting via environment variables:

| Variable | Description | Default |
|----------|-------------|---------|
| `NETDISCO_DB_NAME` | Database name | `netdisco` |
| `NETDISCO_DB_HOST` | Database hostname | `localhost` |
| `NETDISCO_DB_USER` | Database username | `netdisco` |
| `NETDISCO_DB_PASS` | Database password | (empty) |

```bash
# Example: connect to a remote database
export NETDISCO_DB_HOST=db.example.com
export NETDISCO_DB_PASS=s3cret
zig build run -- --mode web
```

### Full Configuration Reference

| Category | Setting | Default | Description |
|----------|---------|---------|-------------|
| **General** | `log_level` | `"warning"` | Log verbosity |
| **Database** | `db_name` | `"netdisco"` | PostgreSQL database name |
| | `db_host` | `"localhost"` | Database host |
| | `db_user` | `"netdisco"` | Database user |
| | `db_pass` | `""` | Database password |
| | `db_port` | `5432` | Database port |
| **Web** | `web_port` | `5000` | HTTP server port |
| | `web_home` | `"/inventory"` | Default landing page |
| | `branding_text` | `"Netdisco"` | Shown in page header |
| | `table_pagesize` | `10` | Rows per table page |
| | `no_auth` | `false` | Disable authentication |
| | `suggest_guest` | `false` | Show guest login option |
| | `navbar_autocomplete` | `true` | Enable search autocomplete |
| | `safe_password_store` | `true` | Use bcrypt for passwords |
| **SNMP** | `snmp_ver` | `3` | Default SNMP version |
| | `snmp_timeout` | `3,000,000` | Timeout in microseconds |
| | `snmp_retries` | `2` | Number of retries |
| | `bulkwalk_off` | `false` | Disable GETBULK |
| | `bulkwalk_repeaters` | `20` | GETBULK max-repetitions |
| **Discovery** | `discover_neighbors` | `true` | Auto-discover LLDP/CDP neighbors |
| | `discover_routed_neighbors` | `true` | Follow L3 routing adjacencies |
| | `discover_waps` | `true` | Discover wireless APs |
| | `discover_phones` | `false` | Discover IP phones |
| | `discover_min_age` | `0` | Minimum seconds between discoveries |
| **MAC Collection** | `macsuck_all_vlans` | `false` | Walk all VLANs for MACs |
| | `macsuck_no_unnamed` | `false` | Skip unnamed ports |
| | `macsuck_bleed` | `false` | Allow MAC bleed across VLANs |
| **Expiration** | `expire_devices` | `60` | Days before device expires |
| | `expire_nodes` | `90` | Days before node expires |
| | `expire_nodes_archive` | `60` | Days to keep archived nodes |
| | `expire_jobs` | `14` | Days to keep finished jobs |
| | `expire_userlog` | `365` | Days to keep user activity log |
| **Workers** | `worker_count` | `4` | Concurrent worker threads |
| | `worker_timeout` | `600` | Max seconds per job |
| | `worker_sleep` | `1` | Seconds between queue checks |
| | `worker_max_deferrals` | `10` | Max deferred retries |
| **Port Control** | `portctl_nameonly` | `false` | Only allow port renaming |
| | `portctl_native_vlan` | `true` | Allow native VLAN changes |
| | `portctl_nowaps` | `false` | Exclude wireless APs |
| | `portctl_nophones` | `false` | Exclude IP phones |
| | `portctl_uplinks` | `false` | Allow on uplink ports |
| **NetBIOS** | `nbtstat_max_age` | `7` | Days before re-query |
| | `nbtstat_response_timeout` | `1` | Seconds to wait |
| **Auth** | `trust_remote_user` | `false` | Trust proxy auth header |
| | `api_token_lifetime` | `3600` | API token validity (seconds) |

---

## Database Setup

### Creating the Database

```bash
sudo -u postgres psql <<EOF
CREATE USER netdisco WITH PASSWORD 'your_password';
CREATE DATABASE netdisco OWNER netdisco;
GRANT ALL PRIVILEGES ON DATABASE netdisco TO netdisco;
EOF
```

### Running Migrations

```bash
zig build run -- --mode deploy
```

### Database Schema

The `migrations/001_initial_schema.sql` creates the following tables:

| Table | Description | Key Columns |
|-------|-------------|-------------|
| `device` | Network devices | ip, dns, layers, vendor, model |
| `device_port` | Interfaces | ip, port, up, speed, remote_ip |
| `device_ip` | Device IP addresses | ip, alias, subnet |
| `device_module` | Hardware modules | ip, index, description |
| `device_vlan` | VLANs per device | ip, vlan, description |
| `device_port_vlan` | VLAN-port mapping | ip, port, vlan |
| `device_port_power` | PoE status | ip, port, power, status |
| `device_power` | Power supplies | ip, module, status |
| `node` | MAC addresses | mac, switch_ip, port, vlan |
| `node_ip` | IP↔MAC mappings | mac, ip, active |
| `node_nbt` | NetBIOS names | mac, ip, nbname |
| `admin` | Job queue | job, action, device, status |
| `users` | User accounts | username, admin, port_control |

---

## Operating Modes

Netdisco-Zig is a single binary with multiple operating modes:

```bash
# Web server mode (default port 5000)
zig build run -- --mode web
zig build run -- --mode web --port 8080

# Backend daemon (processes job queue)
zig build run -- --mode backend

# Discover a single device
zig build run -- --mode discover --device 192.168.1.1

# Deploy database schema
zig build run -- --mode deploy

# Show database statistics
zig build run -- --mode stats

# Custom config directory
zig build run -- --config /etc/netdisco --mode web

# Debug logging
zig build run -- --debug --mode web
```

---

## Web Server

### Starting

```bash
zig build run -- --mode web --port 5000
```

### Routes

| Path | Description |
|------|-------------|
| `/` | Redirects to `/inventory` |
| `/inventory` | Device inventory |
| `/device/<ip>` | Device detail page |
| `/search/device` | Device search |
| `/search/node` | Node (MAC/IP) search |
| `/admin/jobqueue` | Job queue management |
| `/login` | Login page |
| `/logout` | End session |

### Search Type Detection

The web server automatically detects search query types:

| Input | Detected As | Routed To |
|-------|-------------|-----------|
| `00:11:22:33:44:55` | MAC address | Node search |
| `001122334455` | MAC address | Node search |
| `192.168.1.1` | IP address | Device lookup |
| `core-switch` | Hostname | Device search |

---

## REST API

### Endpoints

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/api/v1/object/device` | List all devices (JSON array) |
| `GET` | `/api/v1/object/device/<ip>` | Get single device (JSON object) |
| `GET` | `/api/v1/search/node?q=<query>` | Search nodes |
| `GET` | `/api/v1/queue` | List job queue |
| `POST` | `/api/v1/queue` | Submit a new job |

### Examples

```bash
# List all devices
curl http://localhost:5000/api/v1/object/device

# Get a specific device
curl http://localhost:5000/api/v1/object/device/10.0.0.1

# Search for a MAC address
curl "http://localhost:5000/api/v1/search/node?q=00:11:22:33:44:55"

# Submit a discover job
curl -X POST http://localhost:5000/api/v1/queue \
  -H "Content-Type: application/json" \
  -d '{"action":"discover","device":"10.0.0.1"}'
```

---

## SNMP Discovery

### What Gets Collected

| Data | OID Group | Database Table |
|------|-----------|---------------|
| System info (name, descr, contact, location) | `1.3.6.1.2.1.1.*` | `device` |
| Interface table | `1.3.6.1.2.1.2.2.1.*` | `device_port` |
| Bridge forwarding table (MACs) | `1.3.6.1.2.1.17.4.3.1.*` | `node` |
| ARP table | `1.3.6.1.2.1.4.22.1.2` | `node_ip` |
| LLDP neighbors | `1.0.8802.1.1.2.*` | `device_port` |
| CDP neighbors | `1.3.6.1.4.1.9.9.23.*` | `device_port` |
| Entity physical (serial, model) | `1.3.6.1.2.1.47.1.1.1.1.*` | `device` |
| PoE port status | `1.3.6.1.2.1.105.1.1.1.5` | `device_port_power` |

### Layer Classification

The `layers` field is a 7-character string derived from `sysServices`:

```
Position: 1234567
Example:  0110000  → Layer 2 (switch) + Layer 3 (router)
```

| Position | Layer | Typical Device |
|----------|-------|---------------|
| 1 | Physical (L1) | Hub, repeater |
| 2 | Data Link (L2) | Switch, bridge |
| 3 | Network (L3) | Router |
| 4 | Transport (L4) | — |
| 5-7 | Application (L5-7) | Server, host |

### Helper Methods

```zig
const dev = Device{ .ip = "10.0.0.1", .layers = "0110000" };
dev.hasLayer(2)  // true  — is a switch
dev.hasLayer(3)  // true  — is a router
dev.isSwitch()   // true
dev.isRouter()   // true
```

---

## Authentication & Authorization

### User Roles

| Role | Access Level |
|------|-------------|
| **Admin** (`admin = true`) | Full access, user management |
| **Port Control** (`port_control = true`) | Can modify port settings |
| **Default** | Read-only: search devices, nodes, view reports |

### Auth Configuration

```zig
// Disable authentication entirely
const config = NetdiscoConfig{ .no_auth = true };

// Trust reverse proxy authentication
const config = NetdiscoConfig{ .trust_remote_user = true };
```

---

## Job Queue

### Job Status Lifecycle

```
queued ──→ running ──→ done
                   └──→ error
queued ──→ deferred ──→ queued (retry up to worker_max_deferrals times)
```

### Known Actions

| Action | Device Required | Description |
|--------|:--------------:|-------------|
| `discover` | ✅ | Poll device via SNMP |
| `discoverall` | ❌ | Discover all known devices |
| `macsuck` | ✅ | Collect MAC table |
| `macwalk` | ❌ | Macsuck all L2 devices |
| `arpnip` | ✅ | Collect ARP table |
| `arpwalk` | ❌ | Arpnip all L3 devices |
| `nbtstat` | ✅ | Query NetBIOS names |
| `expire` | ❌ | Delete expired records |
| `portcontrol` | ✅ | Port admin action |
| `portvlan` | ✅ | Change port VLAN |

### Job Status Helpers

```zig
const admin = @import("models/admin.zig");

const job = admin.Admin{ .status = "queued" };
job.isPending()   // true
job.isComplete()  // false

const done_job = admin.Admin{ .status = "done" };
done_job.isPending()   // false
done_job.isComplete()  // true
```

---

## Port Control

### Subactions

| Subaction | SNMP OID Modified | Description |
|-----------|-------------------|-------------|
| `up` | ifAdminStatus → 1 | Enable port |
| `down` | ifAdminStatus → 2 | Disable port |
| `bounce` | down → sleep → up | Restart port |
| `name` | ifAlias | Set port description |
| `vlan` | dot1qPvid | Change access VLAN |
| `power` | pethPsePortAdminEnable | Toggle PoE |

### Safety Guards

```
portctl_nameonly: false      # Only allow renaming (no up/down)
portctl_native_vlan: true    # Allow VLAN changes
portctl_nowaps: false        # Protect wireless APs
portctl_nophones: false      # Protect IP phones
portctl_uplinks: false       # Protect uplink ports (dangerous!)
```

---

## Development Guide

### Project Philosophy

- **Zero runtime dependencies** — Single static binary
- **No hidden allocations** — Functions take buffers, not allocators, where possible
- **Comptime validation** — OID tables and constants checked at compile time
- **Inline tests** — Every source file contains its own tests

### Running Tests

```bash
# Full test suite (247 tests)
zig build test

# Verbose output with test names
zig test src/root.zig

# Test a specific module
zig test src/models/device.zig
zig test src/config/config.zig
zig test src/util/util.zig
zig test src/snmp/snmp.zig
zig test src/web/web.zig
zig test src/backend/backend.zig
zig test src/worker/worker.zig
```

### Adding a New Model

1. Create `src/models/my_model.zig`:

```zig
pub const MyModel = struct {
    id: i32,
    name: []const u8,
    optional_field: ?[]const u8 = null,

    pub fn someHelper(self: MyModel) bool {
        return self.optional_field != null;
    }
};

test "MyModel.someHelper" {
    const m = MyModel{ .id = 1, .name = "test" };
    try std.testing.expect(!m.someHelper());
}
```

2. Register it in `src/models/models.zig`:

```zig
pub const MyModel = @import("my_model.zig").MyModel;
```

3. Run tests: `zig build test`

### Adding a New Worker

1. Add the function in `src/worker/worker.zig`:

```zig
pub fn myAction(device: ?[]const u8) []const u8 {
    if (device) |d| {
        std.log.info("Running myAction on {s}", .{d});
        return "MyAction complete";
    }
    return "MyAction requires a device IP";
}
```

2. Register it in `src/backend/backend.zig` (known_actions + dispatchJob).

3. Add tests and run: `zig build test`

---

## Troubleshooting

### Build Issues

**"error: FileNotFound"**
- Ensure you're in the project root: `ls build.zig` should succeed
- Clean build cache: `rm -rf .zig-cache zig-out && zig build`

**Tests failing**
```bash
# Run with verbose output to see which test failed
zig test src/root.zig 2>&1 | grep FAIL
```

### Runtime Issues

**Database connection failed**
- Verify PostgreSQL is running: `pg_isready`
- Test connection: `psql -U netdisco -h localhost -d netdisco`
- Check environment variables: `env | grep NETDISCO`

**SNMP timeout**
- Verify connectivity: `ping <device_ip>`
- Test SNMP: `snmpget -v2c -c public <device_ip> sysDescr.0`
- Increase timeout in config

**Port 5000 already in use**
```bash
lsof -i :5000
zig build run -- --mode web --port 8080
```
