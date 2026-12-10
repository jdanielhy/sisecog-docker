# Dockerfile para SISECOG-S
# Imagen base oficial de Python
FROM python:3.11-slim

# Establecer variables de entorno
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    FLASK_APP=run.py \
    FLASK_ENV=production \
    HOME=/home/appuser

# Crear usuario no-root para seguridad
RUN groupadd -r appuser && useradd -r -g appuser appuser

# Crear directorio home para appuser (necesario por Gunicorn)
RUN mkdir -p /home/appuser && chown -R appuser:appuser /home/appuser

# Establecer directorio de trabajo
WORKDIR /app

# Instalar dependencias del sistema necesarias
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    libpq-dev \
    curl \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# Crear directorio de uploads con permisos para appuser
RUN mkdir -p /app/app/static/uploads && chown -R appuser:appuser /app/app/static/uploads

# Copiar requirements primero para aprovechar cache de Docker
COPY requirements.txt .

# Instalar dependencias de Python
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Copiar entrypoint script y hacerlo ejecutable
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Copiar el código de la aplicación
COPY . .

# Cambiar propietario de los archivos al usuario appuser (incluyendo entrypoint)
RUN chown -R appuser:appuser /app /entrypoint.sh

# Cambiar a usuario no-root
USER appuser

# Exponer puerto
EXPOSE 5000

# Healthcheck - verifica que la app responde en la raíz
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:5000/ || exit 1

# Usar entrypoint script
ENTRYPOINT ["/entrypoint.sh"]