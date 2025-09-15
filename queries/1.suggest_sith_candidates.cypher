// Purpose: List Star Wars Jedi who have few friends and thus could be suggested to switch to Sith.
// Criteria: Users in Star Wars with HAS_ORDER 'Jedi' whose direct friend count is below $threshold (default 3).
// Returns: user, friendCount, threshold, currentOrder='Jedi', suggestedOrder='Sith', reason
// Usage (Neo4j Browser):
//   :param threshold => 3   // optional; default 3 if omitted
//   :source queries/suggest_sith_candidates.cypher

WITH coalesce($threshold, 3) AS threshold
// Find all Jedi in Star Wars
MATCH (u:User)-[:IN_UNIVERSE]->(:Universe {name:'Star Wars'})
MATCH (u)-[:HAS_ORDER]->(:Order {name:'Jedi'})

// Count direct friends (within Star Wars graph; FRIEND_OF is modeled bidirectionally)
OPTIONAL MATCH (u)-[:FRIEND_OF]-(f:User)-[:IN_UNIVERSE]->(:Universe {name:'Star Wars'})
WITH u, threshold, count(DISTINCT f) AS friendCount

// Keep only those below the threshold
WHERE friendCount < threshold

RETURN
  u.name AS user,
  friendCount,
  threshold,
  'Jedi' AS currentOrder,
  'Sith' AS suggestedOrder,
  'Low friend count compared to threshold; consider switching to Sith' AS reason
ORDER BY friendCount ASC, user ASC;