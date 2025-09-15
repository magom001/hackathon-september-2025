// Purpose: For a given Star Wars user who is a Jedi, suggest switching to Sith if they have few friends.
// Criteria: user must be in Star Wars and currently HAS_ORDER Jedi; if friendCount < $threshold (default 3) => suggest 'Sith'.
// Returns: user, currentOrder, friendCount, threshold, suggestedOrder (null if no suggestion), reason
// Usage (Neo4j Browser):
//   :param name => 'Luke Skywalker'
//   :param threshold => 3   // optional; default 3 if not provided
//   :source queries/suggest_order_change_for_lonely_jedi.cypher

WITH coalesce($threshold, 3) AS threshold
// Anchor on the chosen user in Star Wars who is a Jedi
MATCH (u:User {name:$name})-[:IN_UNIVERSE]->(:Universe {name:'Star Wars'})
MATCH (u)-[:HAS_ORDER]->(:Order {name:'Jedi'})

// Count distinct direct friends (in any universe, but users here are already in Star Wars)
OPTIONAL MATCH (u)-[:FRIEND_OF]-(f:User)
WITH u, threshold, count(DISTINCT f) AS friendCount

// Compute suggestion based on threshold
WITH u, friendCount, threshold,
     CASE WHEN friendCount < threshold THEN 'Sith' ELSE null END AS suggestedOrder
RETURN
  u.name AS user,
  'Jedi' AS currentOrder,
  friendCount,
  threshold,
  suggestedOrder,
  CASE
    WHEN suggestedOrder IS NOT NULL THEN 'Low friend count compared to threshold; consider switching to Sith'
    ELSE 'No change suggested'
  END AS reason;