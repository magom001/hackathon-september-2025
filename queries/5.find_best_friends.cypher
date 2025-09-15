// Purpose: Render the "best friend" (closest by FRIEND_OF hops) of a chosen user as a graph.
//
// How "best friend" is defined:
// 1) Same universe as the chosen user
// 2) Shortest number of FRIEND_OF hops (closest graph distance)
// 3) Tie-breaker A: higher number of mutual friends with the chosen user
// 4) Tie-breaker B: alphabetical by the candidate's name
//
// What this returns (graph-friendly):
// - The shortest path (start --FRIEND_OF...--> bestFriend)
// - Optional 2-hop mutual-friend paths (start -> mf -> bestFriend) to enrich the visualization
// - We return only path values so Neo4j Browser renders a graph by default (no scalar columns)
//
// Usage in Neo4j Browser:
//   :param name => 'Harry Potter'
//   :source queries/find_best_friends.cypher
//
// Notes:
// - FRIEND_OF is modeled in both directions, so we match undirected paths for shortestPath.
// - The *..10 means we cap the search at 10 hops to avoid runaway traversals; adjust as needed.
// - This query is read-only.

// STEP 1: Find the bestFriend candidate and the shortest path to them.
//         We do this in a subquery so we can ORDER and LIMIT cleanly, then return the chosen nodes/path.
CALL {
  // 1.a) Anchor on the chosen user and their Universe
  WITH $name AS name
  MATCH (start:User {name:name})-[:IN_UNIVERSE]->(univ:Universe)

  // 1.b) Consider all other users in the same Universe as candidates
  MATCH (candidate:User)-[:IN_UNIVERSE]->(univ)
  WHERE candidate <> start

  // 1.c) Compute the shortest undirected path via FRIEND_OF edges between start and each candidate
  MATCH p = shortestPath((start)-[:FRIEND_OF*..10]-(candidate))
  WITH start, candidate, p, length(p) AS distance

  // 1.d) Count mutual friends between start and candidate to use as tie-breaker
  OPTIONAL MATCH (start)-[:FRIEND_OF]->(mf:User)-[:FRIEND_OF]->(candidate)
  WITH start, candidate, p, distance, count(DISTINCT mf) AS mutualCount

  // 1.e) Apply ordering: primary = shortest distance, secondary = more mutuals, tertiary = name
  ORDER BY distance ASC, mutualCount DESC, candidate.name ASC
  LIMIT 1

  // 1.f) Return the chosen best friend and the shortest path to them
  RETURN start, candidate AS bestFriend, p AS shortest
}

// STEP 2: Optionally collect 2-hop mutual-friend paths for richer visualization
//         (These are the triads start -> mf -> bestFriend.)
OPTIONAL MATCH mutual = (start)-[:FRIEND_OF]->(:User)-[:FRIEND_OF]->(bestFriend)

// STEP 3: Return only path values (no scalar columns) so Browser renders the result as a graph
WITH collect(shortest) + collect(mutual) AS paths
UNWIND paths AS path
RETURN path;