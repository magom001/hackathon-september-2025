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

## Seeding Sample Graph Data (Neo4j Browser UI)
The file `import/seed_users.cypher` creates 60 `User` nodes (30 Harry Potter + 30 Star Wars) and intra-universe `FRIEND_OF` relationships. It is idempotent (MERGE + uniqueness constraint on `User.name`).

### Steps (UI Only)
1. Open `import/seed_users.cypher` in your editor and copy all contents.
2. Go to Neo4j Browser: http://localhost:7474 and log in.
3. Paste the full script into the Cypher editor pane.
4. (Optional) You can run it in two batches: up to the end of the Star Wars user creation first, then the friendships, if you want to inspect intermediate state.
5. Click Run (or press Shift+Enter). Re-running is safe.

### Visualize the whole graph
```cypher
MATCH (a)-[b]->(c) 
RETURN a,b,c;
```
Add `LIMIT 200` if you later have a larger dataset.

### Quick sanity checks
```cypher
MATCH (u:User) RETURN count(u);            // Expect 60
MATCH (u:User {universe:'Harry Potter'})-[:FRIEND_OF]->(:User {universe:'Star Wars'}) RETURN count(*) AS crossUniverseEdges; // Expect 0
```

### Re-seeding
Simply paste and run again; duplicates will not be created.

### Sample exploration queries
```cypher
// Friends of Harry
MATCH (:User {name:'Harry Potter'})-[:FRIEND_OF]->(f) RETURN f.name;
// Average degree per universe
MATCH (u:User) RETURN u.universe AS universe, avg(size((u)--())) AS avgDegree;
```

### Learn more
Cypher is a very intuitive, pattern-oriented query language; if you can draw the nodes and relationships, you can usually write the query directly. Official introduction & reference: https://neo4j.com/docs/cypher-manual/current/introduction/

> Tip: Using Copilot Chat to draft or refine Cypher queries is a valid and productive workflow—generate, run, inspect the graph visualization, then iterate.