# Linkeout C API

This service is the intended public HTTP boundary for Linkeout. It is written in C17 and uses GNU libmicrohttpd for HTTP handling.

## Requirements

On Ubuntu / WSL 2:

```bash
sudo apt update
sudo apt install -y build-essential cmake pkg-config libmicrohttpd-dev
```

## Build and run

```bash
cmake -S . -B build
cmake --build build
./build/linkeout-api
```

The service listens on port 8080 by default. Set `PORT` to override it.

```bash
curl http://localhost:8080/health
```

## Current limits

Only `GET /health` is implemented. Authentication, request-body parsing, C-to-Prolog orchestration, PostgreSQL access, rate limiting, TLS termination and product endpoints are not implemented. Do not expose this starter service to the public internet.
