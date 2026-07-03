## Purpose

Define the Docker Compose orchestration that brings all 6 services together with proper networking, configuration, and dependency management.

## Requirements

### Requirement: Single docker-compose.yaml orchestrates all services

The project SHALL have a single `docker-compose.yaml` file that defines all six services (5 Firecrawl core + 1 MCP server).

#### Scenario: One command starts everything

- **WHEN** the user runs `docker compose up`
- **THEN** all six services start in the correct dependency order

### Requirement: .env.example provides configuration template

The project SHALL include an `.env.example` file with all required and optional environment variables documented.

#### Scenario: User can start by copying env file

- **WHEN** the user copies `.env.example` to `.env`
- **THEN** `docker compose up` works without further configuration

### Requirement: Services share a Docker network

All services SHALL be on the same Docker network so internal service discovery works by container name.

#### Scenario: MCP servers reach Firecrawl by name

- **WHEN** the Firecrawl MCP server resolves `http://firecrawl:3002`
- **THEN** the request reaches the Firecrawl API container

### Requirement: Only necessary ports are exposed to host

The docker-compose file SHALL expose only the gateway port (80) to the host. All other services communicate over the internal Docker network.

#### Scenario: Internal ports are not exposed

- **WHEN** the user runs `docker compose ps`
- **THEN** only port 80 (gateway) is mapped to the host
