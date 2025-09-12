# MS Hackathon, September 2025

## Getting Started: Neo4j with Docker

Requirements:
- Docker (and Docker Compose plugin) installed

Steps:
1. Clone repository (or ensure you are in project root containing `docker-compose.yml`).
2. Start Neo4j:
   ```bash
   docker compose up -d
   ```
3. Open Neo4j Browser: http://localhost:7474
4. Log in with username: `neo4j` password: `password` (default from `NEO4J_AUTH=neo4j/password`).
5. Stop services:
   ```bash
   docker compose down
   ```
6. Remove all persisted data (DESTROYS database) if you want to reinitialize credentials:
   ```bash
   docker compose down -v
   docker compose up -d
   ```

Notes:
- Credentials are only applied the first time the data volume is empty. After data exists, changing `NEO4J_AUTH` will not reset the password.
- Data is persisted in the named volumes `neo4j_data` (store files) and `neo4j_logs` (logs). Local `./import` and `./plugins` folders are bind mounted for CSV imports and plugins.
- To modify memory settings edit the `NEO4J_server_memory_heap_*` variables in `docker-compose.yml` and restart.