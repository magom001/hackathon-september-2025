// File: queries/seed_users.cypher
// Seeds two universes (Harry Potter, Star Wars) and their users.
// Modeling:
// - Universe as nodes; users link via IN_UNIVERSE.
// - Sex, Type, Alignment, Order (Jedi/Sith), and House are nodes linked from users.
// - Age is a numeric property on User (null for droids). Unknown humanoid ages use a deterministic fallback 20–44.

// Constraints
CREATE CONSTRAINT user_name_unique IF NOT EXISTS FOR (u:User) REQUIRE u.name IS UNIQUE;
CREATE CONSTRAINT universe_name_unique IF NOT EXISTS FOR (univ:Universe) REQUIRE univ.name IS UNIQUE;

// Ensure Universe nodes exist
MERGE (:Universe {name:'Harry Potter'});
MERGE (:Universe {name:'Star Wars'});

// ----------------------
// Harry Potter users
// ----------------------
WITH [
  'Harry Potter','Ron Weasley','Hermione Granger','Ginny Weasley','Fred Weasley','George Weasley','Arthur Weasley','Molly Weasley','Percy Weasley','Bill Weasley','Charlie Weasley','Neville Longbottom','Luna Lovegood','Draco Malfoy','Severus Snape','Albus Dumbledore','Minerva McGonagall','Rubeus Hagrid','Sirius Black','Remus Lupin','Peter Pettigrew','James Potter','Lily Potter','Bellatrix Lestrange','Lucius Malfoy','Narcissa Malfoy','Dolores Umbridge','Cedric Diggory','Cho Chang','Dobby'
] AS hpUsers
MATCH (hp:Universe {name:'Harry Potter'})
UNWIND hpUsers AS name
WITH hp, name,
  'Humanoid' AS t,
  CASE name
    WHEN 'Hermione Granger' THEN 'female'
    WHEN 'Ginny Weasley' THEN 'female'
    WHEN 'Luna Lovegood' THEN 'female'
    WHEN 'Minerva McGonagall' THEN 'female'
    WHEN 'Lily Potter' THEN 'female'
    WHEN 'Bellatrix Lestrange' THEN 'female'
    WHEN 'Narcissa Malfoy' THEN 'female'
    WHEN 'Dolores Umbridge' THEN 'female'
    WHEN 'Cho Chang' THEN 'female'
    ELSE 'male'
  END AS sex,
  CASE
    // Gryffindor
    WHEN name IN ['Harry Potter','Ron Weasley','Hermione Granger','Ginny Weasley','Fred Weasley','George Weasley','Arthur Weasley','Molly Weasley','Percy Weasley','Bill Weasley','Charlie Weasley','Neville Longbottom','Albus Dumbledore','Minerva McGonagall','Rubeus Hagrid','Sirius Black','Remus Lupin','James Potter','Lily Potter'] THEN 'Gryffindor'
    // Slytherin
    WHEN name IN ['Draco Malfoy','Severus Snape','Lucius Malfoy','Narcissa Malfoy','Dolores Umbridge','Bellatrix Lestrange'] THEN 'Slytherin'
    // Ravenclaw
    WHEN name IN ['Luna Lovegood','Cho Chang'] THEN 'Ravenclaw'
    // Hufflepuff
    WHEN name IN ['Cedric Diggory'] THEN 'Hufflepuff'
    ELSE null
  END AS house,
  CASE
    WHEN name IN ['Harry Potter','Ron Weasley','Hermione Granger','Ginny Weasley','Fred Weasley','George Weasley','Arthur Weasley','Molly Weasley','Percy Weasley','Bill Weasley','Charlie Weasley','Neville Longbottom','Luna Lovegood','Albus Dumbledore','Minerva McGonagall','Rubeus Hagrid','Sirius Black','Remus Lupin','James Potter','Lily Potter','Cedric Diggory','Cho Chang','Dobby'] THEN 'Good'
    WHEN name IN ['Bellatrix Lestrange','Lucius Malfoy','Narcissa Malfoy','Dolores Umbridge','Peter Pettigrew'] THEN 'Bad'
    // Ambiguous: Draco, Snape
    WHEN name IN ['Draco Malfoy','Severus Snape'] THEN 'Good'
    ELSE null
  END AS alignment
MERGE (u:User {name:name})
SET u._typeTmp    = t,
    u._sexTmp     = sex,
    // Fallback age for unknown humanoids (deterministic 20–44)
    u._ageTmp     = 20 + (size(name) % 25),
    u._houseTmp   = house,
    u._alignmentTmp = alignment
MERGE (u)-[:IN_UNIVERSE]->(hp)
// Inline link House (if known)
FOREACH (_ IN CASE WHEN house IS NULL THEN [] ELSE [1] END |
  MERGE (h:House {name: house})
  MERGE (u)-[:IN_HOUSE]->(h)
)
// Inline link Alignment (if known)
FOREACH (_ IN CASE WHEN alignment IS NULL THEN [] ELSE [1] END |
  MERGE (al:Alignment {name: alignment})
  MERGE (u)-[:HAS_ALIGNMENT]->(al)
);

// ----------------------
// Star Wars users
// ----------------------
WITH [
  'Luke Skywalker','Leia Organa','Han Solo','Chewbacca','Obi-Wan Kenobi','Anakin Skywalker','Padmé Amidala','Yoda','Mace Windu','Darth Maul','Count Dooku','Qui-Gon Jinn','Rey','Finn','Poe Dameron','Kylo Ren','BB-8','R2-D2','C-3PO','Jabba the Hutt','Lando Calrissian','Boba Fett','Jango Fett','Emperor Palpatine','Greedo','Grand Moff Tarkin','Wedge Antilles','Saw Gerrera','Ahsoka Tano','Admiral Ackbar'
] AS swUsers
MATCH (sw:Universe {name:'Star Wars'})
UNWIND swUsers AS name
// 1) Basic attributes + Order affiliation
WITH sw, name,
  CASE WHEN name IN ['BB-8','R2-D2','C-3PO'] THEN 'Robot' ELSE 'Humanoid' END AS t,
  CASE
    WHEN name IN ['BB-8','R2-D2','C-3PO'] THEN null
    WHEN name IN ['Leia Organa','Padmé Amidala','Rey','Ahsoka Tano'] THEN 'female'
    ELSE 'male'
  END AS sex,
  CASE name
    WHEN name IN ['Yoda','Mace Windu','Obi-Wan Kenobi','Anakin Skywalker','Qui-Gon Jinn','Luke Skywalker','Leia Organa','Rey','Ahsoka Tano'] THEN 'Jedi'
    WHEN name IN ['Darth Maul','Count Dooku','Emperor Palpatine','Kylo Ren'] THEN 'Sith'
    ELSE null
  END AS orderAffiliation
// 2) Alignment for Star Wars: explicit lists, else derive from Order (Jedi=Good, Sith=Bad)
WITH sw, name, t, sex, orderAffiliation,
  CASE
    WHEN name IN ['Luke Skywalker','Leia Organa','Han Solo','Chewbacca','Obi-Wan Kenobi','Padmé Amidala','Yoda','Mace Windu','Qui-Gon Jinn','Rey','Finn','Poe Dameron','BB-8','R2-D2','C-3PO','Lando Calrissian','Wedge Antilles','Ahsoka Tano','Admiral Ackbar'] THEN 'Good'
    WHEN name IN ['Darth Maul','Count Dooku','Anakin Skywalker','Kylo Ren','Jabba the Hutt','Boba Fett','Jango Fett','Emperor Palpatine','Greedo','Grand Moff Tarkin'] THEN 'Bad'
    WHEN orderAffiliation = 'Jedi' THEN 'Good'
    WHEN orderAffiliation = 'Sith' THEN 'Bad'
    ELSE null
  END AS alignment
MERGE (u:User {name:name})
SET u._typeTmp      = t,
    u._sexTmp       = sex,
    // Fallback age for unknown humanoids (deterministic 20–44)
    u._ageTmp       = CASE WHEN t = 'Robot' THEN null ELSE 20 + (size(name) % 25) END,
    u._orderTmp     = orderAffiliation,
    u._alignmentTmp = alignment
MERGE (u)-[:IN_UNIVERSE]->(sw)
// Inline link Order (if known)
FOREACH (_ IN CASE WHEN orderAffiliation IS NULL THEN [] ELSE [1] END |
  MERGE (o:Order {name: orderAffiliation})
  MERGE (u)-[:HAS_ORDER]->(o)
)
// Inline link Alignment (if known)
FOREACH (_ IN CASE WHEN alignment IS NULL THEN [] ELSE [1] END |
  MERGE (al:Alignment {name: alignment})
  MERGE (u)-[:HAS_ALIGNMENT]->(al)
);

// Canonical age overrides (last known age before the character dies). Others use fallback or null.
WITH [
  // Harry Potter
  {name:'Albus Dumbledore', age:115},
  {name:'Severus Snape', age:38},
  {name:'Sirius Black', age:36},
  {name:'Remus Lupin', age:38},
  {name:'Peter Pettigrew', age:38},
  {name:'James Potter', age:21},
  {name:'Lily Potter', age:21},
  {name:'Fred Weasley', age:20},
  {name:'Cedric Diggory', age:17},
  // Star Wars
  {name:'Obi-Wan Kenobi', age:57},
  {name:'Anakin Skywalker', age:45},
  {name:'Padmé Amidala', age:27},
  {name:'Yoda', age:900},
  {name:'Count Dooku', age:83},
  {name:'Jango Fett', age:44},
  {name:'Kylo Ren', age:30},
  {name:'Han Solo', age:66},
  {name:'Leia Organa', age:54},
  {name:'Luke Skywalker', age:53},
  {name:'Grand Moff Tarkin', age:64}
] AS overrides
UNWIND overrides AS o
MATCH (u:User {name:o.name})
SET u._ageTmp = o.age;

// ----------------------
// Harry Potter friendships
// ----------------------
WITH [
  ['Harry Potter','Ron Weasley'],['Harry Potter','Hermione Granger'],['Ron Weasley','Hermione Granger'],
  ['Harry Potter','Ginny Weasley'],['Fred Weasley','George Weasley'],['Arthur Weasley','Molly Weasley'],
  ['Bill Weasley','Charlie Weasley'],['Harry Potter','Neville Longbottom'],['Harry Potter','Luna Lovegood'],
  ['Neville Longbottom','Luna Lovegood'],['Draco Malfoy','Severus Snape'],['Draco Malfoy','Lucius Malfoy'],
  ['Lucius Malfoy','Narcissa Malfoy'],['Albus Dumbledore','Minerva McGonagall'],['Albus Dumbledore','Severus Snape'],
  ['Albus Dumbledore','Harry Potter'],['Rubeus Hagrid','Harry Potter'],['Rubeus Hagrid','Ron Weasley'],
  ['Rubeus Hagrid','Hermione Granger'],['Sirius Black','Harry Potter'],['Remus Lupin','Harry Potter'],
  ['Sirius Black','Remus Lupin'],['James Potter','Lily Potter'],['Albus Dumbledore','Rubeus Hagrid'],
  ['Harry Potter','Dobby'],['Harry Potter','Cedric Diggory'],['Harry Potter','Cho Chang'],
  ['Bellatrix Lestrange','Lucius Malfoy'],['Bellatrix Lestrange','Narcissa Malfoy'],
  ['Severus Snape','Lily Potter'],['Peter Pettigrew','James Potter'],['Peter Pettigrew','Remus Lupin'],
  ['Peter Pettigrew','Sirius Black'],
  // Added Weasley family friendships with the trio
  ['Arthur Weasley','Harry Potter'],['Arthur Weasley','Ron Weasley'],['Arthur Weasley','Hermione Granger'],
  ['Molly Weasley','Harry Potter'],['Molly Weasley','Ron Weasley'],['Molly Weasley','Hermione Granger'],
  ['Fred Weasley','Harry Potter'],['Fred Weasley','Ron Weasley'],['Fred Weasley','Hermione Granger'],
  ['George Weasley','Harry Potter'],['George Weasley','Ron Weasley'],['George Weasley','Hermione Granger'],
  ['Percy Weasley','Harry Potter'],['Percy Weasley','Ron Weasley'],['Percy Weasley','Hermione Granger'],
  ['Bill Weasley','Harry Potter'],['Bill Weasley','Ron Weasley'],['Bill Weasley','Hermione Granger'],
  ['Charlie Weasley','Harry Potter'],['Charlie Weasley','Ron Weasley'],['Charlie Weasley','Hermione Granger'],
  ['Ginny Weasley','Ron Weasley'],['Ginny Weasley','Hermione Granger']
] AS hpRels
UNWIND hpRels AS pair
MATCH (a:User {name:pair[0]})-[:IN_UNIVERSE]->(:Universe {name:'Harry Potter'}),
      (b:User {name:pair[1]})-[:IN_UNIVERSE]->(:Universe {name:'Harry Potter'})
MERGE (a)-[:FRIEND_OF]->(b)
MERGE (b)-[:FRIEND_OF]->(a);

// ----------------------
// Star Wars friendships
// ----------------------
WITH [
  ['Luke Skywalker','Leia Organa'],['Luke Skywalker','Han Solo'],['Han Solo','Leia Organa'],
  ['Han Solo','Chewbacca'],['Luke Skywalker','Obi-Wan Kenobi'],['Obi-Wan Kenobi','Anakin Skywalker'],
  ['Anakin Skywalker','Padmé Amidala'],['Yoda','Obi-Wan Kenobi'],['Yoda','Mace Windu'],
  ['Darth Maul','Emperor Palpatine'],['Count Dooku','Emperor Palpatine'],['Anakin Skywalker','Emperor Palpatine'],
  ['Anakin Skywalker','Count Dooku'],['Rey','Finn'],['Rey','Poe Dameron'],['Finn','Poe Dameron'],
  ['Rey','Kylo Ren'],['Kylo Ren','Emperor Palpatine'],['BB-8','Rey'],['BB-8','Poe Dameron'],
  ['R2-D2','Luke Skywalker'],['C-3PO','R2-D2'],['C-3PO','Luke Skywalker'],['Lando Calrissian','Han Solo'],
  ['Boba Fett','Jango Fett'],['Boba Fett','Jabba the Hutt'],['Greedo','Jabba the Hutt'],
  ['Grand Moff Tarkin','Emperor Palpatine'],['Wedge Antilles','Luke Skywalker'],['Ahsoka Tano','Anakin Skywalker'],
  ['Ahsoka Tano','Obi-Wan Kenobi'],['Saw Gerrera','Ahsoka Tano'],['Saw Gerrera','Obi-Wan Kenobi'],
  ['Admiral Ackbar','Luke Skywalker'],['Admiral Ackbar','Leia Organa'],['Admiral Ackbar','Lando Calrissian'],
  ['R2-D2','Obi-Wan Kenobi']
] AS swRels
UNWIND swRels AS pair
MATCH (a:User {name:pair[0]})-[:IN_UNIVERSE]->(:Universe {name:'Star Wars'}),
      (b:User {name:pair[1]})-[:IN_UNIVERSE]->(:Universe {name:'Star Wars'})
MERGE (a)-[:FRIEND_OF]->(b)
MERGE (b)-[:FRIEND_OF]->(a);

// ----------------------
// Transform Sex and Age properties to nodes and relationships
// ----------------------
// Create uniqueness constraints on new node labels
CREATE CONSTRAINT sex_name_unique IF NOT EXISTS FOR (s:Sex) REQUIRE s.name IS UNIQUE;
CREATE CONSTRAINT type_name_unique IF NOT EXISTS FOR (t:Type) REQUIRE t.name IS UNIQUE;
CREATE CONSTRAINT alignment_name_unique IF NOT EXISTS FOR (a:Alignment) REQUIRE a.name IS UNIQUE;
CREATE CONSTRAINT order_name_unique IF NOT EXISTS FOR (o:Order) REQUIRE o.name IS UNIQUE;
CREATE CONSTRAINT house_name_unique IF NOT EXISTS FOR (h:House) REQUIRE h.name IS UNIQUE;

// Create and link Sex nodes (skip when unknown)
MATCH (u:User)
WHERE u._sexTmp IS NOT NULL
WITH u, u._sexTmp AS sexName
MERGE (s:Sex {name: sexName})
MERGE (u)-[:HAS_SEX]->(s);

// Set Age property on users (null for droids already set via _ageTmp)
MATCH (u:User)
SET u.age = u._ageTmp;

// Create and link Type nodes (skip when unknown)
MATCH (u:User)
WHERE u._typeTmp IS NOT NULL
WITH u, u._typeTmp AS typeName
MERGE (t:Type {name: typeName})
MERGE (u)-[:HAS_TYPE]->(t);

// Safety bulk-linking using staged values (in case inline linking was skipped by planner)
// Alignment (both universes)
MATCH (u:User)
WHERE u._alignmentTmp IS NOT NULL
WITH u, u._alignmentTmp AS alignmentName
MERGE (al:Alignment {name: alignmentName})
MERGE (u)-[:HAS_ALIGNMENT]->(al);

// Order (Star Wars only)
MATCH (u:User)-[:IN_UNIVERSE]->(:Universe {name:'Star Wars'})
WHERE u._orderTmp IS NOT NULL
WITH u, u._orderTmp AS orderName
MERGE (o:Order {name: orderName})
MERGE (u)-[:HAS_ORDER]->(o);

// House (Harry Potter only)
MATCH (u:User)-[:IN_UNIVERSE]->(:Universe {name:'Harry Potter'})
WHERE u._houseTmp IS NOT NULL
WITH u, u._houseTmp AS houseName
MERGE (h:House {name: houseName})
MERGE (u)-[:IN_HOUSE]->(h);

// Cleanup temporary properties if present
MATCH (u:User)
REMOVE u._sexTmp, u._ageTmp, u._typeTmp, u._alignmentTmp, u._orderTmp, u._houseTmp;

// Summary
RETURN {
  totalUsers:        count { MATCH (:User) },
  totalUniverses:    count { MATCH (:Universe) },
  totalSexNodes:     count { MATCH (:Sex) },
  totalTypeNodes:    count { MATCH (:Type) },
  totalAlignmentNodes: count { MATCH (:Alignment) },
  totalOrderNodes:     count { MATCH (:Order) },
  totalHouseNodes:     count { MATCH (:House) }
} AS summary;