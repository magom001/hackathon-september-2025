// Purpose: Suggest communities for a given user based on friends and friends-of-friends memberships.
// Variant: Includes communities even if scores are 0 (no category/subcategory/friend matches).
// Scoring factors (friends-focused):
// - friendScore: friendCount * 10
// - categoryScore: +5 if community shares a category with user's communities, else 0
// - subcategoryScore: +3 if community shares a subcategory with user's communities, else 0
// - memberScore: diminished popularity signal = toInteger(sqrt(memberCount))
//
// Usage (Neo4j Browser):
//   :param name => 'Harry'
//   :source queries/tfl/suggest_communities_for_user_include_zero.cypher

MATCH (u:User {name: $name})-[:IN_COMMUNITY]->(userComm:Community)
WITH u,
     collect(DISTINCT userComm) AS userCommunities,
     collect(DISTINCT userComm.category) AS userCategories,
     collect(DISTINCT userComm.subcategory) AS userSubcategories

// Find friends and friends-of-friends
MATCH (u)-[:FRIEND_OF*1..2]-(friend:User)
WHERE friend <> u

// Find communities of these friends (exclude user's existing communities)
MATCH (friend)-[:IN_COMMUNITY]->(comm:Community)
WHERE NOT comm IN userCommunities

// Count how many of user's friends are in this community
WITH u, comm, userCategories, userSubcategories,
     count(DISTINCT friend) AS friendCount

// Count total members in this community and compute bonuses
MATCH (comm)<-[:IN_COMMUNITY]-(member:User)
WITH comm, userCategories, userSubcategories, friendCount,
     count(DISTINCT member) AS memberCount,
     CASE WHEN comm.category IN userCategories THEN 1 ELSE 0 END AS categoryBonus,
     CASE WHEN comm.subcategory IN userSubcategories THEN 1 ELSE 0 END AS subcategoryBonus

WITH comm.name AS communityName,
     comm.category AS category,
     comm.subcategory AS subcategory,
     friendCount,
     memberCount,
     friendCount * 10 AS friendScore,
     CASE WHEN categoryBonus = 1 THEN 5 ELSE 0 END AS categoryScore,
     CASE WHEN subcategoryBonus = 1 THEN 3 ELSE 0 END AS subcategoryScore,
     toInteger(sqrt(memberCount)) AS memberScore
WITH communityName, category, subcategory, friendCount, memberCount,
     friendScore, categoryScore, subcategoryScore, memberScore,
     (friendScore + categoryScore + subcategoryScore + memberScore) AS totalScore
RETURN communityName, category, subcategory,
       friendCount, memberCount,
       friendScore, categoryScore, subcategoryScore, memberScore,
       totalScore
ORDER BY totalScore DESC, friendCount DESC, memberCount DESC, communityName ASC
LIMIT 5;