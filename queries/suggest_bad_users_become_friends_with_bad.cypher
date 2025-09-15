MATCH (u:User)-[:HAS_ALIGNMENT]->(:Alignment {name:"Bad"})
MATCH (u)-[:IN_UNIVERSE]->(univ:Universe)
MATCH (other:User)-[:IN_UNIVERSE]->(otherUniv:Universe)
WHERE otherUniv <> univ AND other <> u
WITH u, univ, other
ORDER BY rand()
WITH u, univ, collect(DISTINCT other.name)[0..5] AS suggested_friends
RETURN u.name AS user, univ.name AS universe, suggested_friends
ORDER BY user