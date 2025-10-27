enum Mark { unknown, no, maybe, yes }

enum CardLanguage { english, german }

class Player {
  final String id;
  final String name;

  Player({required this.id, required this.name});
}

class CardItem {
  final String id;
  final String name;
  final String category;

  CardItem({required this.id, required this.name, required this.category});
}

const suspectsEN = [
  "Miss Scarlet",
  "Colonel Mustard",
  "Mrs. White",
  "Mr. Green",
  "Mrs. Peacock",
  "Professor Plum",
];

const weaponsEN = [
  "Candlestick",
  "Dagger",
  "Lead Pipe",
  "Revolver",
  "Rope",
  "Wrench",
];

const roomsEN = [
  "Kitchen",
  "Ballroom",
  "Conservatory",
  "Dining Room",
  "Billiard Room",
  "Library",
  "Lounge",
  "Hall",
  "Study",
];

const suspectsDE = [
  "Fräulein Gloria",
  "Oberst von Gatow",
  "Frau Weiß",
  "Reverend Grün",
  "Baronin von Porz",
  "Professor Bloom",
];

const weaponsDE = [
  "Leuchter",
  "Dolch",
  "Heizungsrohr",
  "Revolver",
  "Seil",
  "Schraubenschlüssel",
];

const roomsDE = [
  "Küche",
  "Salon",
  "Wintergarten",
  "Speisezimmer",
  "Billiardzimmer",
  "Bibliothek",
  "Veranda",
  "Halle",
  "Arbeitszimmer",
];

List<CardItem> buildDefaultDeck({CardLanguage language = CardLanguage.english}) {
  final deck = <CardItem>[];
  final suspects = language == CardLanguage.english ? suspectsEN : suspectsDE;
  final weapons = language == CardLanguage.english ? weaponsEN : weaponsDE;
  final rooms = language == CardLanguage.english ? roomsEN : roomsDE;
  
  final categoryName = language == CardLanguage.english ? 'Suspects' : 'Verdächtige';
  final weaponsCategory = language == CardLanguage.english ? 'Weapons' : 'Waffen';
  final roomsCategory = language == CardLanguage.english ? 'Rooms' : 'Räume';

  for (final suspect in suspects) {
    final id = 'suspect:${_normalize(suspect)}';
    deck.add(CardItem(id: id, name: suspect, category: categoryName));
  }

  for (final weapon in weapons) {
    final id = 'weapon:${_normalize(weapon)}';
    deck.add(CardItem(id: id, name: weapon, category: weaponsCategory));
  }

  for (final room in rooms) {
    final id = 'room:${_normalize(room)}';
    deck.add(CardItem(id: id, name: room, category: roomsCategory));
  }

  return deck;
}

String _normalize(String text) {
  return text
      .toLowerCase()
      .replaceAll(' ', '_')
      .replaceAll('ä', 'ae')
      .replaceAll('ö', 'oe')
      .replaceAll('ü', 'ue')
      .replaceAll('ß', 'ss');
}
