# SISECOG-S - Despliegue con Docker

## Requisitos Previos

- Docker 20.10+
- Docker Compose 2.0+

## Inicio Rápido

### 1. Configurar variables de entorno

```bash
cp .env.example .env
# Edita .env con tus valores reales
```

### 2. Construir y levantar los servicios

```bash
# Solo la aplicación y base de datos
docker-compose up -d --build

# Con pgAdmin (herramienta de administración de BD)
docker-compose --profile admin up -d --build
```

### 3. Acceder a la aplicación

- **Aplicación web**: http://localhost:5000
- **pgAdmin** (opcional): http://localhost:5050

## Servicios Incluidos

| Servicio | Puerto | Descripción |
|----------|--------|-------------|
| web | 5000 | Aplicación Flask (SISECOG-S) |
| db | 5432 | PostgreSQL 15 |
| pgAdmin | 5050 | Admin BD (opcional, perfil `admin`) |

## Variables de Entorno Principales

| Variable | Descripción | Requerida |
|----------|-------------|-----------|
| `SECRET_KEY` | Clave secreta Flask (cámbiala en producción) | Sí |
| `POSTGRES_USER` | Usuario PostgreSQL | No (default: postgres) |
| `POSTGRES_PASSWORD` | Password PostgreSQL | No (default: 230386) |
| `POSTGRES_DB` | Nombre de la base de datos | No (default: SIS_SISECOG) |
| `GEMINI_API_KEY` | API Key de Google Gemini | No |
| `OPENAI_API_KEY` | API Key de OpenAI | No |

## Comandos Útiles

```bash
# Ver logs
docker-compose logs -f web

# Reiniciar solo la app
docker-compose restart web

# Ejecutar migraciones manualmente
docker-compose exec web flask db upgrade

# Acceder a shell en el contenedor
docker-compose exec web bash

# Backup de base de datos
docker-compose exec db pg_dump -U postgres SIS_SISECOG > backup.sql

# Restaurar backup
cat backup.sql | docker-compose exec -T db psql -U postgres SIS_SISECOG

# Parar todo
docker-compose down

# Parar y eliminar volúmenes (¡CUIDADO: borra datos!)
docker-compose down -v
```

## Estructura de Volúmenes

- `postgres_data`: Datos persistentes de PostgreSQL
- `pgadmin_data`: Configuración de pgAdmin
- `./app/static/uploads`: Archivos subidos por usuarios (montado del host)
- `./logs`: Logs de la aplicación (montado del host)

## Inicialización Automática

Al levantar por primera vez, el contenedor:
1. Espera a que PostgreSQL esté listo
2. Ejecuta migraciones de Flask-Migrate (`flask db upgrade`)
3. Carga datos iniciales desde `datos_usuarios.sql` y `init_db.py`
4. Inicia Gunicorn con 4 workers

## Producción

Para producción, considera:
1. Cambiar `SECRET_KEY` a un valor seguro aleatorio
2. Usar secrets de Docker Swarm/Kubernetes para passwords
3. Configurar reverse proxy (nginx/Traefik) con SSL
4. Ajustar `workers` en Gunicorn según CPU disponible
5. Configurar backups automáticos de PostgreSQL
6. Usar imagen `postgres:15` (no alpine) para mejor compatibilidad

## Solución de Problemas

### La app no conecta a la BD
```bash
# Verificar que db está healthy
docker-compose ps
docker-compose logs db
```

### Migraciones fallan
```bash
# Ver logs de migración
docker-compose logs web

# Resetear migraciones (CUIDADO: borra datos)
docker-compose down -v
docker-compose up -d --build
```

### Permisos en uploads
```bash
# En el host, asegurar permisos
chmod 755 app/static/uploads
```