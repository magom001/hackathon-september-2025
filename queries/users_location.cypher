// Create a point index for faster geo lookups on user location
CREATE POINT INDEX user_location_point_index IF NOT EXISTS
FOR (u:User) ON (u.location);

// Assign unique geographic point locations (WGS84) to all users.
// Cities: London, Liverpool, Bristol, Brighton, Manchester (12 users each)

UNWIND [
  // London (12)
  {name:'Harry Potter',          city:'London',     district:'Camden Town',      latitude:51.5413, longitude:-0.1433},
  {name:'Ron Weasley',           city:'London',     district:'Hackney',          latitude:51.5450, longitude:-0.0550},
  {name:'Hermione Granger',      city:'London',     district:'Westminster',      latitude:51.4975, longitude:-0.1357},
  {name:'Ginny Weasley',         city:'London',     district:'Southwark',        latitude:51.5035, longitude:-0.0865},
  {name:'Fred Weasley',          city:'London',     district:'Islington',        latitude:51.5380, longitude:-0.1020},
  {name:'George Weasley',        city:'London',     district:'Kensington',       latitude:51.5009, longitude:-0.1930},
  {name:'Arthur Weasley',        city:'London',     district:'Greenwich',        latitude:51.4821, longitude: 0.0052},
  {name:'Molly Weasley',         city:'London',     district:'Hammersmith',      latitude:51.4920, longitude:-0.2237},
  {name:'Percy Weasley',         city:'London',     district:'Brixton',          latitude:51.4613, longitude:-0.1156},
  {name:'Bill Weasley',          city:'London',     district:'Shoreditch',       latitude:51.5270, longitude:-0.0780},
  {name:'Charlie Weasley',       city:'London',     district:'Notting Hill',     latitude:51.5096, longitude:-0.2055},
  {name:'Neville Longbottom',    city:'London',     district:'Canary Wharf',     latitude:51.5054, longitude:-0.0235},
  {name:'Lord Voldemort',        city:'London',     district:'Whitechapel',      latitude:51.5194, longitude:-0.0590},
  {name:'Darth Vader',           city:'London',     district:'Soho',             latitude:51.5136, longitude:-0.1310},

  // Liverpool (12)
  {name:'Luna Lovegood',         city:'Liverpool',  district:'City Centre',      latitude:53.4070, longitude:-2.9917},
  {name:'Draco Malfoy',          city:'Liverpool',  district:'Anfield',          latitude:53.4308, longitude:-2.9608},
  {name:'Severus Snape',         city:'Liverpool',  district:'Toxteth',          latitude:53.3890, longitude:-2.9680},
  {name:'Albus Dumbledore',      city:'Liverpool',  district:'Wavertree',        latitude:53.3950, longitude:-2.9180},
  {name:'Minerva McGonagall',    city:'Liverpool',  district:'Kirkdale',         latitude:53.4300, longitude:-2.9930},
  {name:'Rubeus Hagrid',         city:'Liverpool',  district:'Everton',          latitude:53.4210, longitude:-2.9710},
  {name:'Sirius Black',          city:'Liverpool',  district:'Baltic Triangle',  latitude:53.3940, longitude:-2.9840},
  {name:'Remus Lupin',           city:'Liverpool',  district:'Childwall',        latitude:53.3900, longitude:-2.8900},
  {name:'Peter Pettigrew',       city:'Liverpool',  district:'Speke',            latitude:53.3500, longitude:-2.8500},
  {name:'James Potter',          city:'Liverpool',  district:'West Derby',       latitude:53.4370, longitude:-2.8950},
  {name:'Lily Potter',           city:'Liverpool',  district:'Garston',          latitude:53.3580, longitude:-2.9000},
  {name:'Bellatrix Lestrange',   city:'Liverpool',  district:'Edge Hill',        latitude:53.3995, longitude:-2.9470},

  // Bristol (12)
  {name:'Lucius Malfoy',         city:'Bristol',    district:'Clifton',          latitude:51.4552, longitude:-2.6225},
  {name:'Narcissa Malfoy',       city:'Bristol',    district:'Redland',          latitude:51.4740, longitude:-2.6050},
  {name:'Dolores Umbridge',      city:'Bristol',    district:'Stokes Croft',     latitude:51.4635, longitude:-2.5890},
  {name:'Cedric Diggory',        city:'Bristol',    district:'Harbourside',      latitude:51.4490, longitude:-2.6030},
  {name:'Cho Chang',             city:'Bristol',    district:'Bedminster',       latitude:51.4375, longitude:-2.6020},
  {name:'Dobby',                 city:'Bristol',    district:'Temple Meads',     latitude:51.4496, longitude:-2.5813},
  {name:'Luke Skywalker',        city:'Bristol',    district:'Kingsdown',        latitude:51.4630, longitude:-2.5980},
  {name:'Leia Organa',           city:'Bristol',    district:'Montpelier',       latitude:51.4685, longitude:-2.5920},
  {name:'Han Solo',              city:'Bristol',    district:'Easton',           latitude:51.4630, longitude:-2.5620},
  {name:'Chewbacca',             city:'Bristol',    district:'St Werburghs',     latitude:51.4730, longitude:-2.5760},
  {name:'Obi-Wan Kenobi',        city:'Bristol',    district:'Totterdown',       latitude:51.4405, longitude:-2.5685},
  {name:'Anakin Skywalker',      city:'Bristol',    district:'Bishopston',       latitude:51.4810, longitude:-2.5970},

  // Brighton (12)
  {name:'Padmé Amidala',         city:'Brighton',   district:'The Lanes',        latitude:50.8210, longitude:-0.1400},
  {name:'Yoda',                  city:'Brighton',   district:'Kemptown',         latitude:50.8180, longitude:-0.1230},
  {name:'Mace Windu',            city:'Brighton',   district:'Hove',             latitude:50.8300, longitude:-0.1770},
  {name:'Darth Maul',            city:'Brighton',   district:'Preston Park',     latitude:50.8450, longitude:-0.1460},
  {name:'Count Dooku',           city:'Brighton',   district:'Hanover',          latitude:50.8280, longitude:-0.1255},
  {name:'Qui-Gon Jinn',          city:'Brighton',   district:'Moulsecoomb',      latitude:50.8540, longitude:-0.1150},
  {name:'Rey',                   city:'Brighton',   district:'Seven Dials',      latitude:50.8290, longitude:-0.1500},
  {name:'Finn',                  city:'Brighton',   district:'Patcham',          latitude:50.8720, longitude:-0.1550},
  {name:'Poe Dameron',           city:'Brighton',   district:'Portslade',        latitude:50.8340, longitude:-0.2140},
  {name:'Kylo Ren',              city:'Brighton',   district:'Withdean',         latitude:50.8510, longitude:-0.1580},
  {name:'BB-8',                  city:'Brighton',   district:'Hollingdean',      latitude:50.8480, longitude:-0.1340},
  {name:'R2-D2',                 city:'Brighton',   district:'Ovingdean',        latitude:50.8100, longitude:-0.0650},

  // Manchester (12)
  {name:'C-3PO',                 city:'Manchester', district:'City Centre',       latitude:53.4794, longitude:-2.2453},
  {name:'Jabba the Hutt',        city:'Manchester', district:'Northern Quarter',  latitude:53.4840, longitude:-2.2360},
  {name:'Lando Calrissian',      city:'Manchester', district:'Salford Quays',     latitude:53.4700, longitude:-2.2980},
  {name:'Boba Fett',             city:'Manchester', district:'Didsbury',          latitude:53.4177, longitude:-2.2310},
  {name:'Jango Fett',            city:'Manchester', district:'Chorlton',          latitude:53.4420, longitude:-2.2770},
  {name:'Emperor Palpatine',     city:'Manchester', district:'Ancoats',           latitude:53.4855, longitude:-2.2230},
  {name:'Greedo',                city:'Manchester', district:'Hulme',             latitude:53.4660, longitude:-2.2520},
  {name:'Grand Moff Tarkin',     city:'Manchester', district:'Rusholme',          latitude:53.4570, longitude:-2.2300},
  {name:'Wedge Antilles',        city:'Manchester', district:'Fallowfield',       latitude:53.4440, longitude:-2.2140},
  {name:'Saw Gerrera',           city:'Manchester', district:'Whalley Range',     latitude:53.4490, longitude:-2.2640},
  {name:'Ahsoka Tano',           city:'Manchester', district:'New Islington',     latitude:53.4825, longitude:-2.2190},
  {name:'Admiral Ackbar',        city:'Manchester', district:'Castlefield',       latitude:53.4750, longitude:-2.2530}
] AS row
MATCH (u:User {name: row.name})
SET u.city     = row.city,
    u.district = row.district,
    u.location = point({latitude: row.latitude, longitude: row.longitude, srid:4326});

// Summary of assignment
MATCH (u:User)
RETURN u.city AS city, count(*) AS usersInCity
ORDER BY city;


// Show users near Darth Vader
MATCH (center:User {name:"Darth Vader"})
MATCH (other:User)
WHERE other <> center
  AND other.location IS NOT NULL
  AND point.distance(center.location, other.location) <= 10000
RETURN other, center

// Show users with same interests who live nearby
// Recommendation: users within 10 km of Darth Vader sharing >= 2 interests (excluding existing friends)
MATCH (dv:User {name:'Darth Vader'})
MATCH (dv)-[:INTERESTED_IN]->(dvInt:Interest)<-[:INTERESTED_IN]-(other:User)
WHERE other <> dv
  AND other.location IS NOT NULL
  AND dv.location IS NOT NULL
  AND point.distance(dv.location, other.location) <= 10000
  AND NOT (dv)-[:FRIEND_OF]-(other)          // remove if you want current friends too
WITH dv, other, collect(DISTINCT dvInt.name) AS commonInterests, count(DISTINCT dvInt) AS commonCount
WHERE commonCount >= 2
RETURN other.name AS candidateUser,
       commonCount AS sharedInterestCount,
       commonInterests,
       round(point.distance(dv.location, other.location)/1000.0 * 100)/100 AS kmDistance
ORDER BY sharedInterestCount DESC, kmDistance ASC, candidateUser;