// Purpose: Show all friends of a chosen user as a graph (only paths returned) filtered
// by sex
// Usage (Neo4j Browser):
//   :param name => 'Harry Potter'
//   :param sex => 'female'
//   :source queries/find_female_friends.cypher

// 1) Anchor on the chosen user and their Universe
MATCH (start:User {name:$name})-[:IN_UNIVERSE]->(univ:Universe)

// 2) Match direct friends in the same Universe who are female
MATCH p = (start)-[:FRIEND_OF]-(friend:User)-[:IN_UNIVERSE]->(univ)
MATCH (friend)-[:HAS_SEX]->(:Sex {name:$sex})

// 3) Return only paths so Browser renders a graph
RETURN DISTINCT p;