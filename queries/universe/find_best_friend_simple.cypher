// Purpose: Show the best friend (closest user by FRIEND_OF hops) for a chosen user, simply.
//
// Simple definition of "best friend":
// - Same Universe as the chosen user
// - Shortest number of FRIEND_OF hops
// - Tie-breaker: alphabetical by candidate's name
//
// Returns:
// - Only the shortest path so Neo4j Browser renders a graph by default
//
// Usage in Neo4j Browser:
//   :param name => 'Harry Potter'
//   :source queries/find_best_friend_simple.cypher

// 1) Anchor on the chosen user and their Universe
MATCH (start:User {name:$name})-[:IN_UNIVERSE]->(univ:Universe)

// 2) Consider all other users in the same Universe
MATCH (candidate:User)-[:IN_UNIVERSE]->(univ)
WHERE candidate <> start

// 3) Find the shortest path over FRIEND_OF (undirected) between start and each candidate
MATCH p = shortestPath((start)-[:FRIEND_OF*..10]-(candidate))

// 4) Pick the closest candidate (shortest path), then alphabetical by name
WITH p, candidate, length(p) AS distance
ORDER BY distance ASC, candidate.name ASC
LIMIT 1

// 5) Return only the path so Browser shows a graph
RETURN p;