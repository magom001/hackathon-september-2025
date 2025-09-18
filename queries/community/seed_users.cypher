CREATE CONSTRAINT user_name_unique IF NOT EXISTS FOR (u:User) REQUIRE u.name IS UNIQUE;

// Create Harry Potter users (31)
WITH [
'Harry Potter','Ron Weasley','Hermione Granger','Ginny Weasley','Fred Weasley','George Weasley','Arthur Weasley','Molly Weasley','Percy Weasley','Bill Weasley','Charlie Weasley','Neville Longbottom','Luna Lovegood','Draco Malfoy','Severus Snape','Albus Dumbledore','Minerva McGonagall','Rubeus Hagrid','Sirius Black','Remus Lupin','Peter Pettigrew','James Potter','Lily Potter','Bellatrix Lestrange','Lucius Malfoy','Narcissa Malfoy','Dolores Umbridge','Cedric Diggory','Cho Chang','Dobby','Lord Voldemort'
] AS hpUsers
UNWIND hpUsers AS name
MERGE (u:User {name:name})
SET u.universe='Harry Potter';

// Create Star Wars users (31)
WITH [
'Luke Skywalker','Leia Organa','Han Solo','Chewbacca','Obi-Wan Kenobi','Anakin Skywalker','Padmé Amidala','Yoda','Mace Windu','Darth Maul','Count Dooku','Qui-Gon Jinn','Rey','Finn','Poe Dameron','Kylo Ren','BB-8','R2-D2','C-3PO','Jabba the Hutt','Lando Calrissian','Boba Fett','Jango Fett','Emperor Palpatine','Greedo','Grand Moff Tarkin','Wedge Antilles','Saw Gerrera','Ahsoka Tano','Admiral Ackbar','Darth Vader'
] AS swUsers
UNWIND swUsers AS name
MERGE (u:User {name:name})
SET u.universe='Star Wars';

// Harry Potter friendships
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
['Ginny Weasley','Ron Weasley'],['Ginny Weasley','Hermione Granger'],
// Lord Voldemort relationships
['Lord Voldemort','Bellatrix Lestrange'],['Lord Voldemort','Lucius Malfoy'],
['Lord Voldemort','Severus Snape'],['Lord Voldemort','Draco Malfoy'],['Lord Voldemort','Peter Pettigrew']
] AS hpRels
UNWIND hpRels AS pair
MATCH (a:User {name:pair[0], universe:'Harry Potter'}),(b:User {name:pair[1], universe:'Harry Potter'})
MERGE (a)-[:FRIEND_OF]->(b)
MERGE (b)-[:FRIEND_OF]->(a);

// Star Wars friendships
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
MATCH (a:User {name:pair[0], universe:'Star Wars'}),(b:User {name:pair[1], universe:'Star Wars'})
MERGE (a)-[:FRIEND_OF]->(b)
MERGE (b)-[:FRIEND_OF]->(a);