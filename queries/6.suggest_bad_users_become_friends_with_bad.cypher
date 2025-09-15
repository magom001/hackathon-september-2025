// Purpose: For each Bad-aligned user, suggest up to 5 random users from other universes to befriend.
//
// What this query does (current logic):
// - Finds users with Alignment = "Bad".
// - Identifies their Universe.
// - Picks users from different Universes (cross-universe suggestions), excluding self.
// - Randomizes the candidates and returns up to 5 distinct suggestion names per user.
// - Returns one row per Bad user with their universe name and a list of suggested_friends (names only).
//
// Important notes and limitations:
// - Alignment of suggested users is NOT filtered; suggestions may include Good/Bad/Unknown.
// - Existing friendships are NOT checked. In the seeded data, friendships are intra-universe, so
//   these cross-universe suggestions will typically be new. If your data mixes universes in FRIEND_OF,
//   you may want to add: AND NOT (u)-[:FRIEND_OF]-(other)
// - The number of suggestions is statically limited to 5 via list slicing [0..5]. Adjust as needed.
// - Randomness uses ORDER BY rand(), which is non-deterministic and may be slower on large graphs.
//
// Usage (Neo4j Browser):
//   :source queries/6.suggest_bad_users_become_friends_with_bad.cypher
//   // No parameters. Edit the [0..5] slice below to change per-user suggestion count.

// 1) Find Bad-aligned users
MATCH (u:User)-[:HAS_ALIGNMENT]->(:Alignment {name:"Bad"})

// 2) Anchor each user to their Universe
MATCH (u)-[:IN_UNIVERSE]->(univ:Universe)

// 3) Consider users from a different Universe as cross-universe suggestion candidates
MATCH (other:User)-[:IN_UNIVERSE]->(otherUniv:Universe)
WHERE otherUniv <> univ AND other <> u

// 4) Randomize suggestions to avoid bias and limit to 5 per user via list slicing
WITH u, univ, other
ORDER BY rand()
WITH u, univ, collect(DISTINCT other.name)[0..5] AS suggested_friends

// 5) Return per-user suggestions
RETURN u.name AS user, univ.name AS universe, suggested_friends
ORDER BY user;