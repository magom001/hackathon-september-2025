// Purpose: Suggest that Bad-aligned Harry Potter users with fewer than 3 friends switch their House to Slytherin.
// Logic:
// - Target users in the Harry Potter universe with Alignment = 'Bad'.
// - Count their total direct friends (FRIEND_OF) within the HP universe.
// - Suggest Slytherin if friendCount < 3 and they are not already in Slytherin.
// Returns: user, currentHouse (or '(none)'), friendCount, suggestedHouse='Slytherin', reason.
// Usage (Neo4j Browser):
//   :source queries/suggest_slytherin_for_lonely_bad_hp.cypher

// Anchor: Bad-aligned HP users
MATCH (u:User)-[:IN_UNIVERSE]->(:Universe {name:'Harry Potter'})
MATCH (u)-[:HAS_ALIGNMENT]->(:Alignment {name:'Bad'})
// Exclude those already in Slytherin (no need to suggest switch)
WHERE NOT (u)-[:IN_HOUSE]->(:House {name:'Slytherin'})

// Count total friends (within HP universe)
OPTIONAL MATCH (u)-[:FRIEND_OF]-(f:User)-[:IN_UNIVERSE]->(:Universe {name:'Harry Potter'})
WITH u, count(DISTINCT f) AS friendCount

// Apply the rule: fewer than 3 friends
WHERE friendCount < 3

// Fetch current house (if any) for reporting
OPTIONAL MATCH (u)-[:IN_HOUSE]->(cur:House)
RETURN
  u.name AS user,
  coalesce(cur.name, '(none)') AS currentHouse,
  friendCount,
  'Slytherin' AS suggestedHouse,
  'Bad alignment and low friend count (<3); suggest switching to Slytherin' AS reason
ORDER BY friendCount ASC, user ASC;