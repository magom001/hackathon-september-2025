// Purpose: For a chosen user, suggest Robot users to befriend if they are not already friends.
// Scope: Same Universe as the chosen user. FRIEND_OF is undirected (modeled both directions).
// Ranking: By number of mutual friends with the Robot (desc), then robot's name.
// Usage (Neo4j Browser):
//   :param name => 'Luke Skywalker'
//   :param limit => 5   // optional; default 5
//   :source queries/suggest_robot_friends.cypher

// Anchor on the chosen user and their Universe
MATCH (start:User {name:$name})-[:IN_UNIVERSE]->(univ:Universe)

// Find Robot users in the same Universe that are not already friends with start
MATCH (robot:User)-[:IN_UNIVERSE]->(univ)
MATCH (robot)-[:HAS_TYPE]->(:Type {name:'Robot'})
WHERE robot <> start AND NOT (start)-[:FRIEND_OF]-(robot)

// Compute mutual friends as a score
OPTIONAL MATCH (start)-[:FRIEND_OF]->(mf:User)-[:FRIEND_OF]->(robot)
WITH start, robot, count(DISTINCT mf) AS mutualCount
ORDER BY mutualCount DESC, robot.name ASC

// Apply a dynamic limit via list slicing (avoids LIMIT with variables)
WITH collect({robot: robot, mutualCount: mutualCount})[0..coalesce($limit, 5)] AS rows
UNWIND rows AS row
RETURN row.robot.name AS suggestedRobot, row.mutualCount AS mutualCount;