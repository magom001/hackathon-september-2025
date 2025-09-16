// Purpose: Seed 30 random users with realistic names and random properties for testing.
// - Creates 5 communities: Games, Movies, Travel, Technologies, Business.
// - Creates 30 User nodes (labels :User and :TFL) with random name (First + Last), sex, and age.
// - Randomly assigns ~80% of TFL users to a community (others have none).
// - Ensures each TFL user ends up with at most 3 friends (0–3) among TFL users.
// - No plugins required. Designed to be robust and readable.
//
// Notes:
// - This script only affects nodes labeled :TFL so it won't touch your main datasets.
// - Re-running the script will add more users and edges. If you need a clean slate,
//   you can manually run: MATCH (u:TFL) DETACH DELETE u;
//
// Usage:
//   :source queries/tfl/seed_users.cypher

// 0) Ensure the Community nodes exist
UNWIND ['Games','Movies','Travel','Technologies','Business'] AS cname
MERGE (:Community {name:cname});
WITH 1 AS _

// 1) Create 30 TFL users with realistic names, sex, and age
WITH ['James','John','Robert','Michael','William','David','Richard','Joseph','Thomas','Charles',
      'Mary','Patricia','Jennifer','Linda','Elizabeth','Barbara','Susan','Jessica','Sarah','Karen'] AS firstNames,
     ['Smith','Johnson','Williams','Brown','Jones','Garcia','Miller','Davis','Rodriguez','Martinez',
      'Hernandez','Lopez','Gonzalez','Wilson','Anderson','Thomas','Taylor','Moore','Jackson','Martin',
      'Lee','Perez','Thompson','White','Harris','Sanchez','Clark','Ramirez','Lewis','Robinson',
      'Walker','Young','Allen','King','Wright','Scott','Torres','Nguyen','Hill','Flores',
      'Green','Adams','Nelson','Baker','Hall','Rivera','Campbell','Mitchell','Carter','Roberts',
      'Gomez','Phillips','Evans','Turner','Diaz','Parker','Cruz','Edwards','Collins','Reyes'] AS lastNames
UNWIND range(1,30) AS i
WITH i, firstNames, lastNames,
     firstNames[toInteger(rand()*size(firstNames))] + ' ' + lastNames[toInteger(rand()*size(lastNames))] AS name,
     CASE WHEN rand() < 0.5 THEN 'male' ELSE 'female' END AS sex,
     toInteger(18 + rand()*50) AS age
CREATE (:User:TFL {name:name, sex:sex, age:age});
WITH 1 AS _

// 2) Assign a community to ~80% of TFL users (others have no community)
MATCH (u:TFL)
WITH u WHERE rand() < 0.8
MATCH (c:Community)
WITH u, collect(c) AS communities
WITH u, communities[toInteger(rand()*size(communities))] AS chosenCommunity
MERGE (u)-[:IN_COMMUNITY]->(chosenCommunity);
WITH 1 AS _

// 3) Generate candidate FRIEND_OF edges among TFL users with random weights
//    (one directed edge per pair; we treat FRIEND_OF as undirected in queries)
MATCH (u:TFL)
WITH collect(u) AS users
UNWIND users AS u1
UNWIND users AS u2
WITH u1, u2 WHERE id(u1) < id(u2)
WITH u1, u2, rand() AS w
ORDER BY w
MERGE (u1)-[r:FRIEND_OF]->(u2)
ON CREATE SET r._w = w;
WITH 1 AS _

// 4) Prune edges so every TFL user has at most 3 undirected friends
//    Keep the three lowest-weight edges per user; delete the rest.
MATCH (u:TFL)
CALL {
  WITH u
  MATCH (u)-[r:FRIEND_OF]-(v:TFL)
  WITH r
  ORDER BY coalesce(r._w, 0.0) ASC
  RETURN collect(r)[3..] AS extras
}
UNWIND extras AS rDel
WITH DISTINCT rDel
DELETE rDel;
WITH 1 AS _

// 5) Cleanup temporary weights on remaining TFL friendships
MATCH (:TFL)-[r:FRIEND_OF]-(:TFL)
REMOVE r._w;
WITH 1 AS _

// 6) Summary (only TFL users and their intra-TFL friendships)
MATCH (x:TFL)
WITH x, count { (x)-[:FRIEND_OF]-(:TFL) } AS degree
WITH count(x) AS totalTflUsers, max(degree) AS maxFriendsPerUser
RETURN {
  totalUsersTFL: totalTflUsers,
  totalCommunities: count { MATCH (:Community) },
  totalFriendshipsTFL: count { MATCH (:TFL)-[:FRIEND_OF]-(:TFL) },
  usersWithCommunitiesTFL: count { MATCH (:TFL)-[:IN_COMMUNITY]->(:Community) },
  maxFriendsPerUserTFL: maxFriendsPerUser
} AS summary;