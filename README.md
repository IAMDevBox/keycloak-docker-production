# Keycloak Docker Production

Production-ready Docker Compose configurations for [Keycloak 26.x](https://www.keycloak.org/) with PostgreSQL, reverse proxy, clustering, monitoring, and security hardening.

**Full tutorial**: [Keycloak Docker Compose Production: Complete Deployment Guide](https://www.iamdevbox.com/posts/keycloak-docker-compose-production-deployment-guide/)

## Quick Start

```bash
# Clone
git clone https://github.com/IAMDevBox/keycloak-docker-production.git
cd keycloak-docker-production

# Configure
cp .env.example .env
# Edit .env with your passwords and hostname
# (local test: KC_HOSTNAME=http://localhost:8080)

# Single node
docker compose up -d --build

# Clustered (2 nodes + Nginx)
docker compose -f docker-compose.cluster.yml up -d --build
```

## Build-time vs runtime options

Database vendor, health, metrics and disabled features are **build-time** options, set in the `Dockerfile`. Passwords, hostname and proxy settings are **runtime** options, set in the Compose files. With `start --optimized`, a build-time option that differs at runtime makes Keycloak exit. After changing `KC_FEATURES_DISABLED`, rebuild with `--build`.

Versions before this change ran `start --optimized` on the unbuilt stock image and did not start.

## What's Included

| File | Description |
|------|-------------|
| `docker-compose.yml` | Single-node production setup |
| `docker-compose.cluster.yml` | 2-node HA cluster with Nginx load balancer |
| `Dockerfile` | Required build step for `start --optimized` |
| `nginx/keycloak.conf` | Nginx reverse proxy with TLS, admin restriction, path filtering |
| `.env.example` | Environment variable template |

## Configuration Highlights

- **PostgreSQL tuned** for Keycloak workload (shared_buffers, work_mem, connection limits)
- **Connection pool** sized per Keycloak docs (initial = min = max for best performance)
- **Health checks** on both PostgreSQL and Keycloak (port 9000 management interface)
- **Network isolation** — database on internal-only network
- **Resource limits** — memory and CPU caps to prevent noisy neighbor issues
- **Security hardening** — unused features disabled, admin endpoint restricted
- **Load shedding** — `KC_HTTP_MAX_QUEUED_REQUESTS` prevents cascade failures
- **JSON logging** — structured output for log aggregation (ELK, Loki, etc.)
- **JDBC_PING2 clustering** — no multicast, no external discovery service needed

## Reverse Proxy Options

The included Nginx config restricts public access to only:
- `/realms/` — OIDC/SAML endpoints
- `/resources/` — Static assets (cached 1 year)
- `/.well-known/` — OIDC discovery

Admin console (`/admin/`) is restricted to internal IPs. Health and metrics endpoints are blocked.

For Traefik or Caddy configurations, see the [full tutorial](https://www.iamdevbox.com/posts/keycloak-docker-compose-production-deployment-guide/).

## Related Resources

- [Keycloak Docker Compose Production Guide](https://www.iamdevbox.com/posts/keycloak-docker-compose-production-deployment-guide/) — Full walkthrough with explanations
- [Keycloak High Availability: Clustering Guide](https://www.iamdevbox.com/posts/keycloak-high-availability-clustering-and-production-deployment/) — Clustering concepts and strategies
- [Keycloak Complete Guide](https://www.iamdevbox.com/posts/keycloak-complete-guide-open-source-iam-platform/) — Comprehensive Keycloak overview
- [Keycloak Session Troubleshooting](https://www.iamdevbox.com/posts/keycloak-session-expired-errors-troubleshooting-and-timeout-configuration/) — Session timeout configuration

## License

MIT
