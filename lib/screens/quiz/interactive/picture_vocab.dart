/// Picture-quiz vocabulary: line-art concept -> language -> word.
/// Every word is taken from the app's bundled lesson/game content
/// (game_content.json, word_repo_game_seed.json, authentic curriculum);
/// no translations were invented.
const Map<String, Map<String, String>> kPictureVocab = {
  'water': {
    'afrikaans': 'Water',
    'amharic': 'ውሃ',
    'fula': 'ndiyam',
    'hausa': 'Ruwa',
    'igbo': 'Mmiri',
    'lingala': 'Mai',
    'pidgin': 'Water',
    'shona': 'Mvura',
    'somali': 'Biyo',
    'swahili': 'Maji',
    'twi': 'Nsuo',
    'wolof': 'Ndox',
    'xhosa': 'Amanzi',
    'yoruba': 'Omi',
    'zulu': 'Amanzi',
  },
  'food': {
    'afrikaans': 'Kos',
    'amharic': 'ምግብ',
    'fula': 'nyaamu',
    'hausa': 'Abinci',
    'igbo': 'Nri',
    'lingala': 'Bilei',
    'pidgin': 'Chop',
    'shona': 'Chikafu',
    'somali': 'Cunto',
    'swahili': 'Chakula',
    'twi': 'Aduane',
    'xhosa': 'Ukutya',
    'yoruba': 'Oúnjẹ',
    'zulu': 'Ukudla',
  },
  'house': {
    'afrikaans': 'Huis',
    'amharic': 'ቤት',
    'fula': 'suudu',
    'hausa': 'Gida',
    'igbo': 'Ụlọ',
    'lingala': 'Ndako',
    'pidgin': 'House',
    'shona': 'Imba',
    'somali': 'Guri',
    'swahili': 'Nyumba',
    'twi': 'Fie',
    'wolof': 'Kër',
    'xhosa': 'Ikhaya',
    'yoruba': 'Ilé',
    'zulu': 'Ikhaya',
  },
  'car': {
    'afrikaans': 'Motor',
    'amharic': 'መኪና',
    'hausa': 'Mota',
    'igbo': 'Ụgbọala',
    'lingala': 'Moto',
    'pidgin': 'Motor',
    'shona': 'Mota',
    'somali': 'Baabuur',
    'swahili': 'Gari',
    'twi': 'Kaa',
    'wolof': 'Oto',
    'xhosa': 'Imoto',
    'yoruba': 'Mọ́tò',
    'zulu': 'Imoto',
  },
  'market': {
    'afrikaans': 'Mark',
    'amharic': 'ገበያ',
    'hausa': 'Kasuwa',
    'igbo': 'Ahịa',
    'lingala': 'Zando',
    'pidgin': 'Market',
    'shona': 'Musika',
    'somali': 'Suuq',
    'swahili': 'Soko',
    'twi': 'Gua',
    'wolof': 'Marche',
    'xhosa': 'Imarike',
    'yoruba': 'Ọjà',
    'zulu': 'Imakethe',
  },
  'money': {
    'afrikaans': 'Geld',
    'amharic': 'ገንዘብ',
    'hausa': 'Kudi',
    'igbo': 'Ego',
    'lingala': 'Mbongo',
    'pidgin': 'Money',
    'shona': 'Mari',
    'somali': 'Lacag',
    'swahili': 'Pesa',
    'twi': 'Sika',
    'wolof': 'Xaalis',
    'xhosa': 'Imali',
    'yoruba': 'Owó',
    'zulu': 'Imali',
  },
  'mother': {
    'amharic': 'እናት',
    'fula': 'yumma',
    'hausa': 'Uwa',
    'igbo': 'Nne',
    'lingala': 'mama',
    'pidgin': 'Mama',
    'shona': 'amai',
    'somali': 'hooyo',
    'swahili': 'Mama',
    'twi': 'maame',
    'wolof': 'Yaay',
    'xhosa': 'Umama',
    'yoruba': 'Ìyá',
    'zulu': 'Umama',
  },
  'father': {
    'amharic': 'አባት',
    'fula': 'baaba',
    'hausa': 'Uba',
    'igbo': 'Nna',
    'lingala': 'tata',
    'pidgin': 'Papa',
    'shona': 'baba',
    'somali': 'aabe',
    'swahili': 'Baba',
    'wolof': 'Baay',
    'xhosa': 'Utata',
    'yoruba': 'Bàbá',
    'zulu': 'Ubaba',
  },
  'family': {
    'hausa': 'Iyali',
    'igbo': 'Ezinaụlọ',
    'pidgin': 'Family',
    'swahili': 'Familia',
    'wolof': 'Waa kër',
    'xhosa': 'Usapho',
    'yoruba': 'Ẹ̀bí',
    'zulu': 'Umndeni',
  },
  'book': {
    'hausa': 'Littafi',
    'swahili': 'kitabu',
  },
  'child': {
    'amharic': 'ልጅ',
    'igbo': 'nwatakịrị',
    'shona': 'mwana',
    'swahili': 'mtoto',
    'wolof': 'Xale',
    'yoruba': 'ọmọ',
    'zulu': 'ingane',
  },
  'road': {
    'amharic': 'መንገድ',
    'hausa': 'hanya',
    'somali': 'jid',
    'swahili': 'njia',
    'twi': 'kwan',
    'yoruba': 'ọ̀nà',
    'zulu': 'indlela',
  },
  'rain': {
    'swahili': 'mvua',
    'xhosa': 'imvula',
  },
  'shop': {
    'amharic': 'ሱቅ',
    'swahili': 'duka',
  },
  'school': {
    'swahili': 'shule',
  },
  'pepper': {
    'yoruba': 'Ata',
  },
  'clothing': {
    'yoruba': 'Aṣọ',
  },
  'meat': {
    'shona': 'nyama',
    'somali': 'hilib',
    'yoruba': 'ẹran',
  },
  'tea': {
    'wolof': 'Chai',
  },
  'banana': {
    'swahili': 'ndizi',
  },
  'corn': {
    'yoruba': 'àgbàdo',
  },
  'coffee': {
    'amharic': 'ቡና',
  },
  'chicken': {
    'yoruba': 'adiye',
  },
};

/// Normalises language names used across the app to the keys above.
String pictureVocabLanguageKey(String language) {
  final l = language.trim().toLowerCase();
  if (l.contains('pidgin')) return 'pidgin';
  if (l.startsWith('twi') || l.startsWith('akan')) return 'twi';
  if (l.startsWith('fula') || l.startsWith('fulfulde')) return 'fula';
  return l;
}

/// Concepts that have a real word in [language].
Map<String, String> pictureWordsFor(String language) {
  final key = pictureVocabLanguageKey(language);
  return {
    for (final e in kPictureVocab.entries)
      if (e.value[key] != null) e.key: e.value[key]!,
  };
}

/// Semantic category of each picture concept, used to pick picture-quiz
/// distractors from the same category first (fair, challenging choices
/// instead of absurd pairings such as a drink next to a vehicle).
enum PictureCategory { foodDrink, peopleFamily, placesTransport, objectsNature }

const Map<String, PictureCategory> kPictureCategories = {
  'water': PictureCategory.foodDrink,
  'food': PictureCategory.foodDrink,
  'pepper': PictureCategory.foodDrink,
  'meat': PictureCategory.foodDrink,
  'tea': PictureCategory.foodDrink,
  'banana': PictureCategory.foodDrink,
  'corn': PictureCategory.foodDrink,
  'coffee': PictureCategory.foodDrink,
  'chicken': PictureCategory.foodDrink,
  'mother': PictureCategory.peopleFamily,
  'father': PictureCategory.peopleFamily,
  'family': PictureCategory.peopleFamily,
  'child': PictureCategory.peopleFamily,
  'house': PictureCategory.placesTransport,
  'car': PictureCategory.placesTransport,
  'market': PictureCategory.placesTransport,
  'road': PictureCategory.placesTransport,
  'shop': PictureCategory.placesTransport,
  'school': PictureCategory.placesTransport,
  'money': PictureCategory.objectsNature,
  'book': PictureCategory.objectsNature,
  'rain': PictureCategory.objectsNature,
  'clothing': PictureCategory.objectsNature,
};

PictureCategory? pictureCategoryOf(String concept) =>
    kPictureCategories[concept];

String _picNorm(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');

/// Concepts that may appear as picture distractors for [concept] in a quiz
/// whose pictures are [pictures] (concept -> photo asset, when known).
///
/// A concept is excluded when it is [concept] itself, when its word in this
/// language reads the same as the answer (after unicode-safe normalisation),
/// when it shares the same photo, or when another kept concept already uses
/// the same word or photo. So every tile is a distinct concept with its own
/// distinct picture and word (e.g. meat = "ẹran" and chicken = "adiye" may
/// appear together because both have their own photo and word).
List<String> pictureDistractorConcepts(
  String concept,
  Map<String, String> words,
  Map<String, String> pictures,
) {
  final answer = words[concept];
  if (answer == null) return const [];
  final seenWords = <String>{_picNorm(answer)};
  final seenPhotos = <String>{if (pictures[concept] != null) pictures[concept]!};
  final out = <String>[];
  for (final e in words.entries) {
    if (e.key == concept) continue;
    final w = _picNorm(e.value);
    if (w.isEmpty || seenWords.contains(w)) continue;
    final photo = pictures[e.key];
    if (photo != null && seenPhotos.contains(photo)) continue;
    seenWords.add(w);
    if (photo != null) seenPhotos.add(photo);
    out.add(e.key);
  }
  return out;
}
