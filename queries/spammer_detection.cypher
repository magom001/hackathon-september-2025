// --- Simulated spammers (Droid & Bot) ---

// Create spammer accounts
WITH ['Droid','Bot'] AS spamUsers
UNWIND spamUsers AS name
MERGE (u:User {name:name})
SET u.universe = 'Bots';

// Outbound (mostly one‑way) friend attempts from Droid
WITH 'Droid' AS spammer, [
 'Harry Potter','Ron Weasley','Hermione Granger','Luke Skywalker','Leia Organa','Han Solo',
 'Chewbacca','Yoda','Rey','Finn','Poe Dameron','Ahsoka Tano'
] AS targets
UNWIND targets AS t
MATCH (s:User {name:spammer}),(u:User {name:t})
MERGE (s)-[:FRIEND_OF]->(u);

// Limited reciprocation to Droid (some users respond)
WITH [
 ['Finn','Droid'],
 ['Ron Weasley','Droid'],
 ['Chewbacca','Droid']
] AS recips
UNWIND recips AS pair
MATCH (a:User {name:pair[0]}),(b:User {name:pair[1]})
MERGE (a)-[:FRIEND_OF]->(b);

// Outbound (mostly one‑way) friend attempts from Bot
WITH 'Bot' AS spammer, [
 'Neville Longbottom','Luna Lovegood','Draco Malfoy','Severus Snape','Albus Dumbledore',
 'Minerva McGonagall','Rubeus Hagrid','Sirius Black','Remus Lupin','James Potter',
 'Lily Potter','Bellatrix Lestrange'
] AS targets
UNWIND targets AS t
MATCH (s:User {name:spammer}),(u:User {name:t})
MERGE (s)-[:FRIEND_OF]->(u);

// Limited reciprocation to Bot
WITH [
 ['Neville Longbottom','Bot'],
 ['Luna Lovegood','Bot']
] AS recips
UNWIND recips AS pair
MATCH (a:User {name:pair[0]}),(b:User {name:pair[1]})
MERGE (a)-[:FRIEND_OF]->(b);

// --- Spam candidate detection (out/in FRIEND_OF ratio) ---
MATCH (u:User)
WITH u,
     count { (u)-[:FRIEND_OF]->() } AS outDeg,
     count { ()-[:FRIEND_OF]->(u) } AS inDeg,
     count { (u)-[:FRIEND_OF]->(x) WHERE (x)-[:FRIEND_OF]->(u) } AS reciprocal
WHERE outDeg >= 5
WITH u, outDeg, inDeg, reciprocal,
     toFloat(outDeg) / (CASE WHEN inDeg = 0 THEN 1 ELSE inDeg END) AS outInRatio,
     toFloat(reciprocal) / outDeg AS reciprocity
WHERE outInRatio >= 3.0
  AND reciprocity < 0.4
RETURN u.name AS user,
       outDeg,
       inDeg,
       round(outInRatio,2) AS outInRatio,
       round(reciprocity,2) AS reciprocity
ORDER BY outInRatio DESC, outDeg DESC;