# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a production-ready PostgreSQL monitoring and management stack using Docker Compose. The stack includes PostgreSQL, Prometheus, Grafana, Loki, Promtail, Node Exporter, PostgreSQL Exporter, pgAdmin, and automated backup services.

## Common Commands

### Setup and Initialization
- `./init` - Initialize all configuration files and directory structure
- `cp .env.example .env` - Create environment file (edit passwords before use)

### Docker Operations
- `docker compose up -d` - Start all services in detached mode
- `docker compose down` - Stop and remove all containers
- `docker compose ps` - Show running containers
- `docker compose logs <service>` - View logs for specific service
- `docker compose restart <service>` - Restart specific service

### Backup Operations
- `docker compose --profile backup run --rm postgres_backup /backup.sh` - Run database backup
- Manual backup: `docker-compose exec postgres pg_dump -U ${DB_USER} ${DB_NAME} > backup.sql`

### Monitoring Access
- Grafana: http://localhost:3000 (admin:${GRAFANA_PASSWORD})
- Prometheus: http://localhost:9090
- pgAdmin: http://localhost:8080 (${PGADMIN_EMAIL}:${PGADMIN_PASSWORD})
- Loki: http://localhost:3100

## Architecture

### Core Components
- **PostgreSQL 16.8**: Primary database with optimized production configuration
- **Prometheus**: Metrics collection and storage
- **Grafana**: Visualization and dashboards
- **Loki + Promtail**: Log aggregation and collection
- **PostgreSQL Exporter**: Database metrics for Prometheus
- **Node Exporter**: System metrics
- **pgAdmin**: Database administration interface

### Configuration Structure
- `config/postgresql.conf` - PostgreSQL server configuration with production optimizations
- `config/pg_hba.conf` - PostgreSQL authentication rules
- `config/prometheus.yml` - Prometheus scraping configuration
- `config/postgres_exporter_queries.yaml` - Custom PostgreSQL metrics queries
- `config/loki-config.yml` - Loki log aggregation settings
- `config/promtail-config.yml` - Log collection configuration
- `config/grafana/` - Grafana provisioning (datasources, dashboards)

### Data Persistence
- PostgreSQL data: `postgres_data` volume
- Prometheus data: `prometheus_data` volume  
- Grafana data: `grafana_data` volume
- Loki data: `loki_data` volume
- pgAdmin data: `pgadmin_data` volume
- Backups: `./backups/` directory
- Logs: `./logs/` directory

### Network Architecture
All services communicate through the `postgres_network` bridge network. PostgreSQL is exposed on port 5432 for external connections.

## Important Notes

### Security Considerations
- Change all default passwords in `.env` file before deployment
- PostgreSQL is configured for Docker network access (172.0.0.0/8, 10.0.0.0/8)
- Grafana sign-up is disabled by default

### Performance Configuration
The PostgreSQL configuration in `config/postgresql.conf` is optimized for a 1GB RAM VPS:
- `shared_buffers = 256MB` (25% of RAM)
- `effective_cache_size = 768MB` (75% of RAM)
- Adjust these values based on your server specifications

### Backup Strategy
- Automated backups retain 7 days of history
- Backups are compressed and stored in `./backups/`
- Use backup profile to run manual backups: `docker-compose --profile backup run --rm postgres_backup /backup.sh`

## Environment Variables

Required variables in `.env`:
- `DB_NAME`, `DB_USER`, `DB_PASSWORD` - PostgreSQL configuration
- `GRAFANA_PASSWORD` - Grafana admin password  
- `PGADMIN_EMAIL`, `PGADMIN_PASSWORD` - pgAdmin credentials
