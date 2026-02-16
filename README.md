# Netdisco-Zig

[![Tests](https://img.shields.io/badge/tests-247%20passing-brightgreen)]()
[![Zig](https://img.shields.io/badge/zig-0.15%2B-orange)]()
[![License](https://img.shields.io/badge/license-BSD--3--Clause-blue)]()

A high-performance Zig port of [App::Netdisco](https://metacpan.org/pod/App::Netdisco), the open-source network management tool for L2/L3 networks.

## What is Netdisco?

Netdisco is a network management tool that:

- **Discovers** network devices via SNMP (v1/v2c/v3)
- **Collects** MAC address tables (L2 forwarding) and ARP tables (L3 mappings)
- **Tracks** which hosts are connected to which switch ports
- **Provides** a web interface for searching devices, nodes, and port information
- **Manages** port configuration (admin up/down, VLAN changes, descriptions)
- **Schedules** background polling jobs on configurable intervals

This Zig port targets minimal binary size, zero allocations in hot paths, and single-binary deployment with no runtime dependencies.

## Quick Start

```bash
# Clone and build
git clone https://github.com/dmaynor/netdisco-zig.git
cd netdisco-zig
zig build

# Run the application
./zig-out/bin/netdisco_zig

# Or build and run in one step
zig build run

# Run the test suite (247 tests)
zig build test
```

## Architecture

```
netdisco-zig/
├── src/
│   ├── main.zig            # Primary entrypoint (CLI argument parsing)
│   ├── root.zig            # Library root (re-exports all modules + constants)
│   ├── models/             # Data models mapping to PostgreSQL tables
│   │   ├── models.zig      # Module index (16 model types)
│   │   ├── device.zig      # Network device with hasLayer/isSwitch/isRouter
│   │   ├── node.zig        # MAC addresses on switch ports with OUI extraction
│   │   ├── admin.zig       # Job queue with status lifecycle
│   │   ├── user.zig        # Authentication (isAdmin/hasPortControl)
│   │   ├── device_port.zig # Port state (isUp/isAdminUp/isTrunk/hasNeighbor)
│   │   └── ...             # VLANs, IPs, modules, power, OUI, NetBIOS
│   ├── config/
│   │   └── config.zig      # 35+ settings with env var overrides
│   ├── db/
│   │   └── db.zig          # PostgreSQL connection management
│   ├── snmp/
│   │   └── snmp.zig        # SNMP client, 20+ OIDs, BER encoding
│   ├── web/
│   │   └── web.zig         # HTTP router with search type detection
│   ├── backend/
│   │   └── backend.zig     # Job dispatcher with action validation
│   ├── worker/
│   │   └── worker.zig      # Task plugins (discover, macsuck, arpnip, etc.)
│   └── util/
│       └── util.zig        # MAC formatting, uptime, ACL, private IP detection
├── migrations/
│   └── 001_initial_schema.sql
├── build.zig               # Build configuration
├── build.zig.zon           # Package dependencies
└── docs/                   # In-depth documentation
```

## Operating Modes

```bash
# Start the web server
zig build run -- --mode web --port 5000

# Start the backend job daemon
zig build run -- --mode backend

# Discover a single device
zig build run -- --mode discover --device 192.168.1.1

# Deploy the database schema
zig build run -- --mode deploy

# Show database statistics
zig build run -- --mode stats
```

## Testing

```bash
# Run all 247 tests via the build system
zig build test

# Run tests directly with verbose output
zig test src/root.zig

# Run tests for a specific module
zig test src/models/device.zig
zig test src/config/config.zig
zig test src/util/util.zig
```

### Test Coverage

| Module | Tests | Coverage |
|--------|-------|----------|
| **util** | 37 | MAC formatting (10 formats), uptime (9), isPrivateIp (8), ACL/permission (10) |
| **worker** | 29 | All 8 worker functions, requiresDevice (7), isBulkAction (6) |
| **backend** | 29 | Job dispatch (9), isKnownAction (10), port control subactions (8) |
| **snmp** | 25 | Version conversion (6), client init (4), data structs (6), OIDs (5), oidToString (4) |
| **web** | 21 | All routes (10), 404/unknown endpoint, isMacSearch (5), isIpSearch (3) |
| **models.device** | 21 | hasLayer (10 + boundaries), isSwitch/isRouter (4), displayName (5), construction |
| **config** | 19 | All 12 config groups, connectionString (3), overrides, sanity checks |
| **root** | 15 | Constants (4), cross-module workflows (11) |
| **models.admin** | 12 | JobStatus conversion (3), isPending/isComplete (6), job construction (3) |
| **models.node** | 11 | extractOui (9 MAC formats), struct construction |
| **models.device_port** | 11 | isUp (3), isAdminUp (2), hasNeighbor (2), isTrunk (3), full construction |
| **models.user** | 10 | isAdmin (3), hasPortControl (3), struct defaults, combinations |
| **db** | 5 | Init, config, counts, connection string |
| **models** | 2 | Module compilation, cross-model smoke test |

## Design Principles

- **Zero dependencies at runtime** — Single static binary, no shared libraries
- **Comptime safety** — OID tables and string formatting validated at compile time
- **No hidden allocations** — Buffer-based APIs (`formatMacIeee`, `formatUptime`, `connectionString`)
- **Inline tests** — Tests live alongside the code they verify (Zig convention)
- **Fail-fast** — Functions return errors rather than silently degrading

## Requirements

- **Zig** 0.15+ (master branch)
- **PostgreSQL** 13+ (for database features — requires pg.zig integration)
- Network access to SNMP-enabled devices (for discovery)

## License

BSD-3-Clause — same as the original Netdisco project.

## See Also

- [Original Netdisco (Perl)](https://github.com/netdisco/netdisco)
- [Netdisco-Rust](https://github.com/dmaynor/netdisco-rust) — The Rust port
- [Documentation](docs/) — In-depth usage guide
