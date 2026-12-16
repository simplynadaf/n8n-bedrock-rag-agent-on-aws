#!/usr/bin/env bash
# Starts Postgres with the pgvector extension next to n8n (same Docker network),
# with a random password saved to a chmod 600 file.
set -euo pipefail
NET="${N8N_NETWORK:-n8n_default}"
ENVF="/tmp/n8n-rag-pgvector.env"
umask 077
PASS=$(openssl rand -hex 16)
echo "PGVECTOR_PASSWORD=$PASS" > "$ENVF"
echo "==> Starting pgvector/pgvector:pg16 on Docker network $NET"
docker run -d --name n8n-pgvector --network "$NET" --restart unless-stopped \
  -e POSTGRES_USER=rag -e POSTGRES_PASSWORD="$PASS" -e POSTGRES_DB=rag \
  -v n8n_pgvector:/var/lib/postgresql/data pgvector/pgvector:pg16 >/dev/null
until docker exec n8n-pgvector pg_isready -U rag -q; do sleep 1; done
docker exec n8n-pgvector psql -U rag -d rag -qc "CREATE EXTENSION IF NOT EXISTS vector;"
echo "==> pgvector $(docker exec n8n-pgvector psql -U rag -d rag -tAc "SELECT extversion FROM pg_extension WHERE extname='vector'") is ready"
echo "    n8n credential: host n8n-pgvector, database rag, user rag, port 5432"
echo "    password saved to $ENVF (only you can read it)"
