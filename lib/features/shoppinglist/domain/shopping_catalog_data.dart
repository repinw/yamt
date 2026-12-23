// The catalog is data; one name per line would only make it longer.
// dart format off
/// The products the app knows from the start, those of one kind together,
/// with German and English names. Within a group, earlier names are the more
/// common products; the tray offers them first.
const shoppingCatalogGroups = <({List<String> de, List<String> en})>[
  (de: [
    'Äpfel', 'Apfel', 'Bananen', 'Banane', 'Birnen', 'Birne', 'Orangen',
    'Orange', 'Mandarinen', 'Mandarine', 'Clementinen', 'Zitronen',
    'Zitrone', 'Limetten', 'Limette', 'Weintrauben', 'Trauben', 'Erdbeeren',
    'Himbeeren', 'Heidelbeeren', 'Blaubeeren', 'Beeren', 'Kiwi', 'Mango',
    'Ananas', 'Melone', 'Wassermelone', 'Pfirsiche', 'Pfirsich',
    'Nektarinen', 'Pflaumen', 'Kirschen', 'Avocado', 'Avocados',
    'Granatapfel', 'Datteln', 'Feigen', 'Obst',
  ], en: [
    'Apples', 'Apple', 'Bananas', 'Banana', 'Lemon', 'Lime', 'Grapes',
    'Strawberries', 'Blueberries', 'Pear', 'Orange', 'Kiwi', 'Mango',
    'Avocado', 'Avocados',
  ]),
  (de: [
    'Tomaten', 'Tomate', 'Gurke', 'Gurken', 'Paprika', 'Zwiebeln', 'Zwiebel',
    'Knoblauch', 'Kartoffeln', 'Kartoffel', 'Karotten', 'Karotte', 'Möhren',
    'Möhre', 'Zucchini', 'Aubergine', 'Auberginen', 'Brokkoli', 'Blumenkohl',
    'Kohl', 'Rotkohl', 'Weißkohl', 'Kohlrabi', 'Lauch', 'Porree', 'Sellerie',
    'Spargel', 'Pilze', 'Champignons', 'Mais', 'Kürbis', 'Süßkartoffeln',
    'Süßkartoffel', 'Ingwer', 'Radieschen', 'Rote Bete', 'Fenchel',
    'Rosenkohl', 'Frühlingszwiebeln', 'Schalotten', 'Chili', 'Gemüse',
  ], en: [
    'Tomatoes', 'Tomato', 'Cucumber', 'Onions', 'Onion', 'Garlic',
    'Potatoes', 'Carrots', 'Pepper', 'Mushrooms', 'Ginger', 'Zucchini',
    'Chili',
  ]),
  (de: [
    'Salat', 'Kopfsalat', 'Eisbergsalat', 'Rucola', 'Feldsalat', 'Spinat',
    'Petersilie', 'Basilikum', 'Schnittlauch', 'Koriander', 'Minze', 'Dill',
    'Kräuter', 'Thymian', 'Rosmarin',
  ], en: [
    'Lettuce', 'Spinach', 'Parsley', 'Basil',
  ]),
  (de: [
    'Brot', 'Vollkornbrot', 'Toastbrot', 'Baguette', 'Ciabatta',
    'Knäckebrot', 'Wraps', 'Tortillas', 'Fladenbrot',
  ], en: [
    'Toast', 'Bread', 'Toast bread', 'Baguette', 'Ciabatta', 'Wraps',
    'Tortillas',
  ]),
  (de: [
    'Brötchen', 'Semmeln', 'Croissants', 'Croissant', 'Brezeln', 'Brezel',
    'Laugenbrezel',
  ], en: [
    'Rolls', 'Bagels', 'Croissants', 'Croissant',
  ]),
  (de: [
    'Kuchen', 'Torte', 'Muffins', 'Donuts',
  ], en: [
    'Cake', 'Muffins', 'Donuts',
  ]),
  (de: [
    'Hackfleisch', 'Hack', 'Rinderhack', 'Fleisch', 'Hähnchen',
    'Hähnchenbrust', 'Hühnchen', 'Putenbrust', 'Pute', 'Steak', 'Steaks',
    'Schnitzel', 'Rindfleisch', 'Schweinefleisch', 'Gulasch', 'Würstchen',
    'Wurst', 'Bratwurst', 'Salami', 'Schinken', 'Speck', 'Aufschnitt',
  ], en: [
    'Chicken', 'Beef', 'Mince', 'Ham', 'Bacon', 'Sausages', 'Steak',
    'Steaks',
  ]),
  (de: [
    'Lachs', 'Fisch', 'Thunfisch', 'Garnelen', 'Forelle', 'Kabeljau',
    'Hering',
  ], en: [
    'Salmon', 'Fish', 'Shrimps', 'Tuna',
  ]),
  (de: [
    'Milch', 'Vollmilch', 'Hafermilch', 'Mandelmilch', 'Sojamilch',
    'Buttermilch', 'Sahne', 'Schlagsahne', 'Kefir',
  ], en: [
    'Milk', 'Cream', 'Kefir',
  ]),
  (de: [
    'Eier', 'Ei',
  ], en: [
    'Eggs',
  ]),
  (de: [
    'Butter', 'Käse', 'Margarine', 'Gouda', 'Mozzarella', 'Feta', 'Parmesan',
    'Frischkäse', 'Hüttenkäse', 'Quark', 'Magerquark', 'Joghurt', 'Jogurt',
    'Skyr', 'Schmand', 'Saure Sahne', 'Crème fraîche', 'Pudding', 'Tofu',
    'Hummus',
  ], en: [
    'Cheese', 'Yogurt', 'Yoghurt', 'Gouda', 'Mozzarella', 'Feta', 'Parmesan',
    'Skyr', 'Tofu', 'Hummus',
  ]),
  (de: [
    'Tiefkühlgemüse', 'Erbsen', 'Pommes', 'Fischstäbchen', 'Tiefkühlbeeren',
    'Eiswürfel', 'Nuggets', 'Chicken Nuggets', 'Kroketten', 'Rahmspinat',
  ], en: [
    'Frozen peas', 'Fries',
  ]),
  (de: [
    'Eis',
  ], en: [
    'Ice cream',
  ]),
  (de: [
    'Pizza', 'Tiefkühlpizza',
  ], en: [
    'Pizza',
  ]),
  (de: [
    'Nudeln', 'Spaghetti', 'Pasta', 'Penne', 'Fusilli', 'Lasagne', 'Gnocchi',
  ], en: [
    'Noodles', 'Spaghetti', 'Pasta', 'Penne', 'Fusilli', 'Lasagne',
    'Gnocchi',
  ]),
  (de: [
    'Reis', 'Haferflocken', 'Basmatireis', 'Müsli', 'Cornflakes', 'Mehl',
    'Couscous', 'Bulgur', 'Quinoa', 'Linsen', 'Kichererbsen', 'Bohnen',
    'Grieß', 'Paniermehl', 'Nüsse', 'Mandeln', 'Walnüsse', 'Erdnüsse',
  ], en: [
    'Rice', 'Oats', 'Flour', 'Lentils', 'Nuts', 'Couscous', 'Bulgur',
    'Quinoa',
  ]),
  (de: [
    'Gehackte Tomaten', 'Passierte Tomaten', 'Tomatenmark', 'Dosentomaten',
    'Kokosmilch', 'Brühe', 'Gemüsebrühe', 'Suppe', 'Fertigsuppe',
    'Instantsuppe', 'Ravioli', 'Marmelade', 'Konfitüre', 'Honig',
    'Nutella', 'Erdnussbutter', 'Tahini', 'Zucker', 'Backpulver', 'Hefe',
    'Vanillezucker',
  ], en: [
    'Canned tomatoes', 'Jam', 'Honey', 'Sugar',
  ]),
  (de: [
    'Olivenöl', 'Salz', 'Pfeffer', 'Gewürze', 'Kreuzkümmel', 'Paprikapulver',
    'Curry', 'Zimt', 'Oregano', 'Öl', 'Rapsöl', 'Sonnenblumenöl', 'Essig',
    'Balsamico', 'Senf', 'Ketchup', 'Mayonnaise', 'Mayo', 'Sojasoße',
    'Sojasauce', 'Pesto',
  ], en: [
    'Salt', 'Olive oil', 'Oil', 'Vinegar', 'Mustard', 'Curry', 'Oregano',
    'Ketchup', 'Mayonnaise', 'Pesto',
  ]),
  (de: [
    'Kaffee', 'Kaffeebohnen', 'Espresso', 'Kaffeepads', 'Kapseln',
  ], en: [
    'Coffee', 'Espresso',
  ]),
  (de: [
    'Tee', 'Grüntee',
  ], en: [
    'Tea',
  ]),
  (de: [
    'Mineralwasser', 'Wasser', 'Sprudel',
  ], en: [
    'Water',
  ]),
  (de: [
    'Orangensaft', 'Saft', 'Apfelsaft', 'Apfelschorle', 'Schorle', 'Cola',
    'Limo', 'Limonade', 'Eistee',
  ], en: [
    'Juice', 'Lemonade', 'Cola',
  ]),
  (de: [
    'Bier', 'Radler',
  ], en: [
    'Beer',
  ]),
  (de: [
    'Wein', 'Rotwein', 'Weißwein', 'Sekt', 'Prosecco', 'Wodka', 'Gin',
  ], en: [
    'Wine', 'Gin',
  ]),
  (de: [
    'Schokolade', 'Süßigkeiten', 'Gummibärchen', 'Bonbons', 'Proteinriegel',
    'Riegel', 'Müsliriegel',
  ], en: [
    'Chocolate', 'Sweets',
  ]),
  (de: [
    'Kekse', 'Chips', 'Salzstangen', 'Popcorn', 'Cracker', 'Bananenchips',
  ], en: [
    'Cookies', 'Crisps', 'Chips', 'Popcorn', 'Cracker',
  ]),
  (de: [
    'Zahnpasta', 'Duschgel', 'Shampoo', 'Zahnbürste', 'Seife', 'Deo',
    'Deodorant', 'Creme', 'Sonnencreme', 'Rasierer', 'Tampons', 'Binden',
    'Wattepads', 'Taschentücher',
  ], en: [
    'Toothpaste', 'Soap', 'Shampoo', 'Tampons',
  ]),
  (de: [
    'Pflaster', 'Tabletten', 'Medikamente', 'Ibuprofen', 'Paracetamol',
    'Vitamine',
  ], en: [
    'Medicine', 'Ibuprofen', 'Paracetamol',
  ]),
  (de: [
    'Windeln', 'Feuchttücher', 'Babynahrung',
  ], en: [
    'Diapers',
  ]),
  (de: [
    'Spülmittel', 'Toilettenpapier', 'Küchenrolle', 'Müllbeutel', 'Spültabs',
    'Reiniger', 'Allzweckreiniger', 'Klopapier', 'Schwämme', 'Alufolie',
    'Frischhaltefolie', 'Backpapier', 'Batterien', 'Kerzen',
  ], en: [
    'Dish soap', 'Toilet paper', 'Paper towels', 'Bin bags',
  ]),
  (de: [
    'Waschmittel', 'Weichspüler',
  ], en: [
    'Laundry detergent',
  ]),
  (de: [
    'Katzenfutter', 'Hundefutter', 'Katzenstreu',
  ], en: [
    'Cat food', 'Dog food',
  ]),
  (de: [
    'Blumen', 'Blumenerde',
  ], en: [
    'Flowers',
  ]),
];
