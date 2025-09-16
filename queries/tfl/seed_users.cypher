// Purpose: Seed 30 random users with realistic names and random properties for testing.
// - Creates 5 communities: Games, Movies, Travel, Technologies, Business.
// - Creates 30 User nodes (label :User) with random name (First + Last), sex, and age.
// - Randomly assigns ~80% of users to a community (others have none).
// - Ensures each user ends up with at most 3 friends (0–3) among all users.
// - No plugins required. Designed to be robust and readable.
//
// Notes:
// - This script only affects nodes labeled :User.
// - Re-running the script will add more users and edges. If you need a clean slate,
//   you can manually run: MATCH (u:User) DETACH DELETE u;
//
// Usage:
//   :source queries/tfl/seed_users.cypher

// 0) Ensure the Community nodes exist
UNWIND ['Games','Movies','Travel','Technologies','Business'] AS cname
MERGE (:Community {name:cname});
WITH 1 AS _

// 1) Create 30 users with realistic names, sex, and age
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
CREATE (:User {name:name, sex:sex, age:age});
WITH 1 AS _

// 2) Assign a community to ~80% of users (others have no community)
MATCH (u:User)
WITH u WHERE rand() < 0.8
MATCH (c:Community)
WITH u, collect(c) AS communities
WITH u, communities[toInteger(rand()*size(communities))] AS chosenCommunity
MERGE (u)-[:IN_COMMUNITY]->(chosenCommunity);
WITH 1 AS _

// 3) Generate candidate FRIEND_OF edges among users with random weights
MATCH (u:User)
WITH collect(u) AS users
UNWIND users AS u1
UNWIND users AS u2
WITH u1, u2 WHERE id(u1) < id(u2)
WITH u1, u2, rand() AS w
ORDER BY w
MERGE (u1)-[r:FRIEND_OF]->(u2)
ON CREATE SET r._w = w;
WITH 1 AS _

// 4) Prune edges so every user has at most 3 undirected friends
MATCH (u:User)
CALL {
  WITH u
  MATCH (u)-[r:FRIEND_OF]-(v:User)
  WITH r
  ORDER BY coalesce(r._w, 0.0) ASC
  RETURN collect(r)[3..] AS extras
}
UNWIND extras AS rDel
WITH DISTINCT rDel
DELETE rDel;
WITH 1 AS _

// 5) Cleanup temporary weights on remaining friendships
MATCH (:User)-[r:FRIEND_OF]-(:User)
REMOVE r._w;
WITH 1 AS _

// 6) Summary (only User nodes and their friendships)
MATCH (x:User)
WITH x, count { (x)-[:FRIEND_OF]-(:User) } AS degree
WITH count(x) AS totalUsers, max(degree) AS maxFriendsPerUser
RETURN {
  totalUsers: totalUsers,
  totalCommunities: count { MATCH (:Community) },
  totalFriendships: count { MATCH (:User)-[:FRIEND_OF]-(:User) },
  usersWithCommunities: count { MATCH (:User)-[:IN_COMMUNITY]->(:Community) },
  maxFriendsPerUser: maxFriendsPerUser
} AS summary;