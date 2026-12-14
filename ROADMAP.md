# eafrei Roadmap

This document shows what's done in eafrei and what's planned in eafrei.

### Completed stuff

These features are implemented in eafrei.

- Core HTTP/1.1 static file server
- TLS/HTTPS support via `rustls`
- In-memory file caching and chunked disk streaming
- On-the-fly Gzip response compression with `Vary: Accept-Encoding`
- Reverse proxy with Round-Robin Load Balancing, body streaming and active background health checks
- PHP FastCGI integration over TCP loopback or Unix sockets
- Zero downtime configuration reload
- Shared per-IP rate limiting (Limiter) and path travelsal protection (cap-std)
- Built-in local SMTP inbox

### Planned

These features are not yet implemented in eafrei.

- Configurable multi-threaded Tokio runtime while keeping a low memory footprint
- Path-based and host-based routing for forwarding multiple apps to different backends
- HTTP/2 support (ALPN `h2`)
- WebSocket proxying
- Brotli / Zstd response compression alongside Gzip
- Automatic TLS certificate provisioning via ACME (Let's Encrypt)
- Native Windows Service support (running in the background without an open `cmd` window)
- Password hashing for mail accounts with Argon2id (replacing the current custom BLAKE3 scheme), with migration of existing accounts

### How to help

If you want to help with implementing planned features in eafrei, you can contribute to it. Contribution rules are in [CONTRIBUTING.md](CONTRIBUTING.md).
