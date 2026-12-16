# Docker Observability Stack — Nginx HTTPS + Prometheus + Grafana

Stack completo y reproducible de **monitorización y observabilidad** para servidores Linux y contenedores Docker, expuesto exclusivamente a través de **Nginx con HTTPS endurecido** (TLS 1.2/1.3 y cabeceras de seguridad) y con **Grafana autoprovisionado** desde el primer arranque.

## Arquitectura

```mermaid
flowchart LR
    U["Navegador / Admin"] -- "HTTPS :443" --> N["Nginx Reverse Proxy (TLS 1.2/1.3)"]
    N -- "/" --> G["Grafana (Auto-provisionado)"]
    N -- "/prometheus/" --> P["Prometheus + Alert Rules"]
    G -- "PromQL" --> P
    P -- "scrape :9100" --> NE["Node Exporter (Métricas Host)"]
    P -- "scrape :8080" --> CA["cAdvisor (Métricas Docker)"]
```

## Decisiones técnicas y de seguridad

- **Exposición mínima de puertos:** Solo Nginx publica `80/TCP` (redirección a HTTPS y `/health`) y `443/TCP`. Prometheus, Grafana, Node Exporter y cAdvisor permanecen aislados en la red interna `monitoring-net`.
- **Hardening HTTP/TLS:** `server_tokens off`, TLS 1.2/1.3, HSTS, `X-Content-Type-Options`, `X-Frame-Options` y `Referrer-Policy`.
- **Infraestructura declarativa (Zero-Click Provisioning):** El datasource de Prometheus y el dashboard inicial de Grafana (`Linux Host & Contenedores — Overview`) se cargan automáticamente al levantar el stack.
- **Alertas listas para usar:** Reglas en [`prometheus/alert_rules.yml`](prometheus/alert_rules.yml) para caída de servicios (`TargetDown`), CPU > 85%, RAM > 85% y disco libre < 15%.
- **Gestión segura de secretos:** Credenciales externas mediante `.env` (ignorado en Git) con plantilla en `.env.example`.

## Despliegue rápido (3 pasos)

Requisitos: **Docker** + **Docker Compose v2** + **OpenSSL**.

```bash
# 1. Clonar el repositorio
git clone https://github.com/JohnDSil/docker-observability-stack.git
cd docker-observability-stack

# 2. Inicializar .env y generar certificado TLS local
./scripts/init-stack.sh

# 3. Levantar todo el stack en segundo plano
docker compose up -d
```

### Accesos una vez levantado

| Servicio | URL | Notas |
| :--- | :--- | :--- |
| **Grafana** | `https://localhost/` | Usuario/clave definidos en `.env` |
| **Prometheus** | `https://localhost/prometheus/` | Targets en `/prometheus/targets` y alertas en `/prometheus/alerts` |
| **Healthcheck Nginx** | `http://localhost/health` | Devuelve `200 OK` |

## Estructura del proyecto

```text
docker-observability-stack/
├── docker-compose.yml
├── .env.example
├── scripts/
│   └── init-stack.sh
├── nginx/
│   ├── nginx.conf
│   ├── conf.d/observability.conf
│   └── certs/
├── prometheus/
│   ├── prometheus.yml
│   └── alert_rules.yml
└── grafana/
    ├── provisioning/
    │   ├── datasources/prometheus.yml
    │   └── dashboards/dashboards.yml
    └── dashboards/system-overview.json
```

## Comandos útiles de verificación

```bash
# Ver estado de contenedores y healthchecks
docker compose ps

# Validar configuración de Prometheus sin reiniciar
docker compose exec prometheus promtool check config /etc/prometheus/prometheus.yml

# Ver logs en tiempo real del proxy inverso
docker compose logs -f nginx

# Detener y limpiar contenedores (conservando volúmenes)
docker compose down
```
