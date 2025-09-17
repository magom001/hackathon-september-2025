CREATE CONSTRAINT interest_name_unique IF NOT EXISTS FOR (i:Interest) REQUIRE i.name IS UNIQUE;

// Seed Interests
WITH [
  'Conquering the World',
  'Dark Magic',
  'Knitting',
  'Cycling',
  'Building Death Stars',
  'Becoming immortal',
  'Power',
  'Flying'
] AS interests
UNWIND interests AS name
MERGE (i:Interest {name:name});


// ...existing code...

// ...existing code...

// User -> Interest relationships
WITH [
  // Flying
  ['Harry Potter','Flying'],
  ['Anakin Skywalker','Flying'],

  // Knitting
  ['Molly Weasley','Knitting'],
  ['Darth Vader','Knitting'],          // added

  // Dark Magic
  ['Lucius Malfoy','Dark Magic'],
  ['Bellatrix Lestrange','Dark Magic'],
  ['Narcissa Malfoy','Dark Magic'],
  ['Darth Vader','Dark Magic'],
  ['Lord Voldemort','Dark Magic'],
  ['Emperor Palpatine','Dark Magic'],

  // Conquering the World
  ['Darth Vader','Conquering the World'],
  ['Lord Voldemort','Conquering the World'],
  ['Emperor Palpatine','Conquering the World'],

  // Becoming immortal
  ['Darth Vader','Becoming immortal'],
  ['Lord Voldemort','Becoming immortal'],
  ['Emperor Palpatine','Becoming immortal'],

  // Power
  ['Darth Vader','Power'],
  ['Lord Voldemort','Power'],
  ['Emperor Palpatine','Power'],

  // Building Death Stars
  ['Darth Vader','Building Death Stars'],
  ['Emperor Palpatine','Building Death Stars'],

  // Cycling
  ['Ron Weasley','Cycling']            // added
] AS userInterestPairs
UNWIND userInterestPairs AS pair
MATCH (u:User {name:pair[0]}), (i:Interest {name:pair[1]})
MERGE (u)-[:INTERESTED_IN]->(i);

// ...existing code...

// Recommend potential friends for Darth Vader/Vador based on >=2 shared interests.
// Excludes existing FRIEND_OF connections; orders by number of common interests desc.

MATCH (dv:User)
WHERE dv.name IN ['Darth Vader','Darth Vador']
WITH dv LIMIT 1
MATCH (dv)-[:INTERESTED_IN]->(int:Interest)<-[:INTERESTED_IN]-(other:User)
WHERE other <> dv
  AND NOT (dv)-[:FRIEND_OF]-(other)          // skip current friends (assuming undirected via two directed edges)
WITH other, collect(DISTINCT int.name) AS commonInterests, count(DISTINCT int) AS commonCount
WHERE commonCount >= 2
RETURN other.name AS candidateUser,
       commonCount AS sharedInterestCount,
       commonInterests
ORDER BY sharedInterestCount DESC, candidateUser;