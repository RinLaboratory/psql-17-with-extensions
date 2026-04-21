FROM postgres:17

# Instalar extensiones del sistema
RUN apt-get update && apt-get install -y \
    postgresql-17-postgis-3 \
    postgresql-17-postgis-3-scripts \
    postgresql-17-cron \
    postgresql-contrib-17 \
    build-essential \
    git \
    postgresql-server-dev-17 \
  && rm -rf /var/lib/apt/lists/*

# Instalar pgvector
RUN git clone https://github.com/pgvector/pgvector.git \
  && cd pgvector \
  && make \
  && make install \
  && cd .. \
  && rm -rf pgvector

# Configurar extensiones que requieren preload
RUN echo "shared_preload_libraries = 'pg_cron,pg_stat_statements'" >> /usr/share/postgresql/postgresql.conf.sample
