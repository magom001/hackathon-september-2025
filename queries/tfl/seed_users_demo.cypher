CREATE (n4:User {name: "Harry"})<-[:FRIEND_OF]-(n11:User {name: "Maria"})<-[:FRIEND_OF]-(n4)-[:FRIEND_OF]->(n8:User {name: "Julia"})-[:FRIEND_OF]->(n4)-[:FRIEND_OF]->(n2:User {name: "Lucy"})-[:FRIEND_OF]->(n5:User {name: "John"})-[:FRIEND_OF]->(n2)-[:FRIEND_OF]->(n4)-[:IN_COMMUNITY]->(:Community {category: "motors", subcategory: "cars", name: "Automobiles"}),
(n10:Community {category: "animals", subcategory: "dogs", name: "Dogs"})<-[:IN_COMMUNITY]-(n3:User {name: "Peter"})-[:FRIEND_OF]->(n5)-[:FRIEND_OF]->(n3)-[:IN_COMMUNITY]->(n0:Community {category: "motors", subcategory: "morocycles", name: "Motorcycles"}),
(n10)<-[:IN_COMMUNITY]-(n6:User {name: "Kate"})-[:FRIEND_OF]->(n2)-[:FRIEND_OF]->(n6)-[:IN_COMMUNITY]->(n7:Community {category: "gardening", subcategory: "flowers", name: "Flowers"})<-[:IN__COMMUNITY]-(n8),
(:Community {category: "motors", subcategory: "cars", name: "BMW"})<-[:IN_COMMUNITY]-(n5)-[:IN_COMMUNITY]->(n0),
(n10)<-[:IN_COMMUNITY]-(n2)-[:IN__COMMUNITY]->(n7),
(:Community {category: "gardening", subcategory: "vegetables", name: "Vegetables"})<-[:IN_COMMUNITY]-(n11)-[:IN_COMMUNITY]->(:Community {category: "animals", subcategory: "cats", name: "Cats"}),
()