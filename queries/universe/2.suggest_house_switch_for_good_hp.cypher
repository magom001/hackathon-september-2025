// Purpose: Suggest House switches for Harry Potter users with Good alignment.
// Logic: For each Good user who currently has a House, find the other House where they have the most friends.
// Suggest switching if that other House has at least $threshold (default 1) more friends than the current House.
// Returns: user, currentHouse, suggestedHouse, curCount, altCount, improvement, reason.
// Usage (Neo4j Browser):
//   :param threshold => 1   // optional; default 1
//   :source queries/suggest_house_switch_for_good_hp.cypher

// Anchor: Good-aligned HP users who have a current House
MATCH (u:User)-[:IN_UNIVERSE]->(:Universe {name:'Harry Potter'})
MATCH (u)-[:HAS_ALIGNMENT]->(:Alignment {name:'Good'})
MATCH (u)-[:IN_HOUSE]->(cur:House)

// Compute the best alternative House (by friend count), excluding current
CALL {
  WITH u, cur
  MATCH (u)-[:FRIEND_OF]-(f:User)-[:IN_UNIVERSE]->(:Universe {name:'Harry Potter'})
  MATCH (f)-[:IN_HOUSE]->(fh:House)
  WHERE fh <> cur
  WITH fh, count(DISTINCT f) AS cnt
  ORDER BY cnt DESC, fh.name ASC
  LIMIT 1
  RETURN fh AS alt, cnt AS altCount
}

// Compute how many friends the user has in their current House
CALL {
  WITH u, cur
  MATCH (u)-[:FRIEND_OF]-(f:User)-[:IN_UNIVERSE]->(:Universe {name:'Harry Potter'})
  MATCH (f)-[:IN_HOUSE]->(cur)
  RETURN count(DISTINCT f) AS curCount
}

WITH u, cur, alt, altCount, curCount, coalesce($threshold, 1) AS threshold
// Keep only meaningful suggestions
WHERE alt IS NOT NULL AND altCount >= curCount + threshold

RETURN
  u.name AS user,
  cur.name AS currentHouse,
  alt.name AS suggestedHouse,
  curCount,
  altCount,
  (altCount - curCount) AS improvement,
  'More friends in suggested house by at least threshold' AS reason
ORDER BY improvement DESC, user ASC, suggestedHouse ASC;