# Netdisco-Zig

A Zig port of the [App::Netdisco](https://metacpan.org/pod/App::Netdisco) network management tool.

## Overview

Netdisco is a network management tool for L2/L3 networks. It discovers devices via SNMP, collects MAC and ARP tables, and provides a web interface for searching and managing the network.

This port reimplements the application in Zig using:

- **std.http** - HTTP server
- **Raw UDP** - SNMP client with BER encoding
- **zig-yaml** - YAML configuration parsing (planned)
- **pg.zig** - PostgreSQL client (planned)

## Project Structure

```
netdisco-zig/
├── src/
│   ├── main.zig            # Primary entrypoint
│   ├── root.zig            # Library root module
│   ├── models/             # Data models (Device, Node, Port, etc.)
│   ├── config/             # Configuration loading
│   ├── db/                 # Database layer (PostgreSQL)
│   ├── snmp/               # SNMP client (OIDs, BER encoding)
│   ├── web/                # HTTP router and handlers
│   ├── backend/            # Backend job daemon
│   ├── worker/             # Task plugins
│   └── util/               # MAC formatting, uptime, networking
├── migrations/             # SQL schema migrations
├── build.zig               # Build configuration
├── build.zig.zon           # Package dependencies
└── README.md
```

## Building

```bash
# Build
zig build

# Run
./zig-out/bin/netdisco_zig

# Run tests
zig build test
```

## Test Results

All 18 unit tests pass:
- Device model: hasLayer, displayName
- Node model: extractOui
- User model: isAdmin
- Config: defaults, connectionString
- Utility: formatMacIeee, formatUptime, isPrivateIp
- SNMP client: init
- Web router: init
- Backend: init
- Workers: discover, expire

## Requirements

- Zig 0.15+
- PostgreSQL 13+ (for database features)
