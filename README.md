# Simple MCP Search and Fetch

Self-hosted [Firecrawl](https://github.com/firecrawl/firecrawl) with [Firecrawl MCP](https://github.com/firecrawl/firecrawl-mcp-server), all orchestrated via Docker Compose.

## Architecture

```mermaid
flowchart LR
    subgraph Host["Host Machine"]
        client["Cursor / Claude Desktop"]
    end

    subgraph Docker["Docker Network"]
        fmc["firecrawl-mcp<br/>port 8080<br/>(HTTP streamable)"]
        fc["firecrawl API<br/>port 3002"]
        pw["playwright-service<br/>port 3000"]
        rd["redis<br/>port 6379"]
        rm["rabbitmq<br/>port 5672"]
        pg["nuq-postgres<br/>port 5432"]
    end

    ext["DuckDuckGo"]

    client -- "http://server:8080/mcp" --> fmc
    fmc --> fc
    fc --> pw
    fc --> rd
    fc --> rm
    fc --> pg
    fc --> ext
```

## Services

| Service              | Port       | Description                            |
| -------------------- | ---------- | -------------------------------------- |
| `firecrawl` | 3002 (configurable) | Firecrawl API (includes search via DuckDuckGo) |
| `playwright-service` | (internal) | Browser scraping microservice          |
| `redis`              | (internal) | Cache / rate limiting                  |
| `rabbitmq`           | (internal) | Message queue                          |
| `nuq-postgres`       | (internal) | Database                               |
| `firecrawl-mcp`      | 8080       | Firecrawl MCP server (HTTP streamable) |

## Prerequisites

- Docker Compose
- At least 8 GB RAM (16 GB recommended)

## Quick Start

1. **Create your `.env` file:**

    ```bash
    cp .env.example .env
    ```

2. **Edit `.env`** and set at minimum:
   - `BULL_AUTH_KEY` — change from `CHANGEME` to a secure value

3. **Build and start:**

    ```bash
    docker compose up --build
    ```

    First run will pull images. Subsequent runs are faster.

4. **Verify:**

    ```bash
    # Firecrawl API
    curl http://localhost:3002

    # Firecrawl MCP (HTTP streamable)
    curl -H "Accept: application/json, text/event-stream" http://localhost:8080/mcp
    ```

## MCP Client Configuration

### Cursor

Add to `.cursor/mcp.json`:

```json
{
  "mcpServers": {
    "firecrawl": {
      "url": "http://<server-ip>:8080/mcp"
    }
  }
}
```

### Claude Desktop

Add to `claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "firecrawl": {
      "command": "curl",
      "args": [
        "-H",
        "Accept: application/json, text/event-stream",
        "http://<server-ip>:8080/mcp"
      ]
    }
  }
}
```

Replace `<server-ip>` with your machine's IP address (e.g., `192.168.1.x`). Use `localhost` only if the MCP client runs on the same machine.

## Configuration

All settings are controlled via `.env`. See `.env.example` for the full list of options:

| Category             | Key vars                                                                    |
| -------------------- | --------------------------------------------------------------------------- |
| **Image tags**       | `FIRECRAWL_IMAGE_TAG`, `PLAYWRIGHT_IMAGE_TAG`, `NUQ_POSTGRES_IMAGE_TAG`     |
| **Ports**            | `PORT` (host), `INTERNAL_PORT` (container)                                  |
| **Database**         | `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`                         |
| **Workers**          | `NUM_WORKERS_PER_QUEUE`, `CRAWL_CONCURRENT_REQUESTS`, `MAX_CONCURRENT_JOBS` |
| **Firecrawl MCP**    | `FIRECRAWL_API_URL`, `FIRECRAWL_API_KEY`                                    |
| **AI (optional)**    | `OPENAI_API_KEY`, `OLLAMA_BASE_URL`, `MODEL_NAME`                           |
| **Proxy (optional)** | `PROXY_SERVER`, `PROXY_USERNAME`, `PROXY_PASSWORD`                          |

## Management

```bash
# Start in background
docker compose up -d

# View logs
docker compose logs -f

# Restart a single service
docker compose restart firecrawl-mcp

# Stop everything
docker compose down

# Stop and remove volumes (resets database/cache)
docker compose down -v
```

## Known Limitations

- **Self-hosted Firecrawl** does not include `/agent` and `/browser` endpoints; MCP tools for these will fail.
- **nuq-postgres** is amd64-only and runs under Rosetta emulation on Apple Silicon; performance may be reduced.
- No TLS/HTTPS — add a reverse proxy (e.g., Caddy, Traefik) for production use.

## Data Persistence

Docker volumes persist data across restarts:

| Volume       | Service      | Contents       |
| ------------ | ------------ | -------------- |
| `pg-data`    | nuq-postgres | Database files |
| `redis-data` | redis        | Cached data    |
