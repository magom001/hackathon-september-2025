// Purpose: Suggest top 5 people for a user to befriend, fast.
// Criteria: Friends-of-the-user's direct friends (best friends), who are NOT already friends with the user, in the same Universe.
// Ranking: By how many of the user's direct friends are connected to the suggested person (score desc), then name.
//
// Why this is fast:
// - We define "best friends" as the user's direct FRIEND_OF neighbors (distance 1), avoiding global shortest-path scans.
// - This keeps the query local to the user's neighborhood.
//
// Usage (Neo4j Browser):
//   :param name => 'Harry Potter'
//   :source queries/suggest_from_best_friends.cypher

// 1) Anchor on the chosen user and their Universe
MATCH (start:User {name:$name})-[:IN_UNIVERSE]->(univ:Universe)

// 2) Get the user's direct friends in the same Universe (treat as "best friends")
MATCH (start)-[:FRIEND_OF]-(bf:User)-[:IN_UNIVERSE]->(univ)

// 3) From best friends, find their friends who aren't already friends with start
MATCH (bf)-[:FRIEND_OF]->(sugg:User)-[:IN_UNIVERSE]->(univ)
WHERE sugg <> start
  AND NOT (start)-[:FRIEND_OF]-(sugg)

// 4) Score and return top 5
WITH sugg, count(DISTINCT bf) AS score
ORDER BY score DESC, sugg.name ASC
LIMIT 5
RETURN sugg.name AS suggestedUser, score;