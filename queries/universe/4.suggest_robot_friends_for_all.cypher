// Purpose: Suggest Robot friends for all non-robot users who have at least one robot in their universe
// and are not already friends with that robot.
// Scope: Per universe; FRIEND_OF is undirected (modeled both directions).
// Ranking: Per user, by number of mutual friends with the robot (desc), then robot's name.
// Parameters:
//   :param perUserLimit => 3   // optional; default 3 suggestions per user
// Usage (Neo4j Browser):
//   :param perUserLimit => 3
//   :source queries/suggest_robot_friends_for_all.cypher

// Find robot users and their universes
MATCH (robot:User)-[:HAS_TYPE]->(:Type {name:'Robot'})
MATCH (robot)-[:IN_UNIVERSE]->(univ:Universe)

// Candidate start users: same universe, not a robot, not already friends with the robot
MATCH (start:User)-[:IN_UNIVERSE]->(univ)
WHERE start <> robot
  AND NOT (start)-[:HAS_TYPE]->(:Type {name:'Robot'})
  AND NOT (start)-[:FRIEND_OF]-(robot)

// Compute mutual friends between start and robot
OPTIONAL MATCH (start)-[:FRIEND_OF]->(mf:User)-[:FRIEND_OF]->(robot)
WITH start, robot, count(DISTINCT mf) AS mutualCount

// Order within each user group
ORDER BY start.name ASC, mutualCount DESC, robot.name ASC

// For each user, keep only top N robot suggestions via list slicing (no variable LIMIT)
WITH start, collect({robot: robot, mutualCount: mutualCount})[0..coalesce($perUserLimit, 3)] AS suggs
UNWIND suggs AS s
RETURN
  start.name AS user,
  s.robot.name AS suggestedRobot,
  s.mutualCount AS mutualCount
ORDER BY user ASC, mutualCount DESC, suggestedRobot ASC;