
WITH [
    ['Bad guys','Evil','Villains'],
    ['World conquerors','Evil','Villains'],
    ['Dark Magic Lovers','Evil','Enthusiast'],
    ['Good guys','Good','Heroes'],
    ['Kittens','Animals','Cats'],
    ['Cat lovers','Animals','Cats']
] AS communities
UNWIND communities AS community
MERGE (c:Community {
    name:community[0],
    category:community[1],
    subcategory:community[2]
    })

WITH ['Darth Vader', 'Lord Voldemort', 'Emperor Palpatine'] AS users
UNWIND users as user
MATCH (u:User {name:user})
MATCH (c:Community {name:'World conquerors'})
MATCH (c2:Community {name:'Bad guys'})
MERGE (u)-[:IN_COMMUNITY]->(c)
MERGE (u)-[:IN_COMMUNITY]->(c2)

WITH ['Peter Pettigrew', 'Lord Voldemort'] AS users
UNWIND users as user
MATCH (u:User {name:user})
MATCH (c:Community {name:'Dark Magic Lovers'})
MERGE (u)-[:IN_COMMUNITY]->(c)

WITH ['Harry Potter', 'Albus Dumbledore', 'Hermione Granger', 'Ron Weasley', 'Lily Potter', 'James Potter'] AS users
UNWIND users as user
MATCH (u:User {name:user})
MATCH (c:Community {name:'Good guys'})
MERGE (u)-[:IN_COMMUNITY]->(c)

WITH ['Albus Dumbledore', 'Hermione Granger', 'Dobby'] AS users
UNWIND users as user
MATCH (u:User {name:user})
MATCH (c:Community {name:'Kittens'})
MERGE (u)-[:IN_COMMUNITY]->(c)

WITH ['Lord Voldemort'] AS users
UNWIND users as user
MATCH (u:User {name:user})
MATCH (c:Community {name:'Cat lovers'})
MERGE (u)-[:IN_COMMUNITY]->(c)

MATCH (c:Community)
MATCH (u:User)-[:IN_COMMUNITY]->(c)
MATCH (u)-[:FRIEND_OF*1]->(f:User)
MATCH (u1:User {name: 'Severus Snape'})
RETURN c, u, f, u1

