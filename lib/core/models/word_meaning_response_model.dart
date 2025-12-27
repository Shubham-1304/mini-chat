class WordMeaningResponse {
  final String? word;
  final List<Phonetic>? phonetics;
  final List<Meaning>? meanings;
  final License? license;
  final List<String>? sourceUrls;

  WordMeaningResponse({
    this.word,
    this.phonetics,
    this.meanings,
    this.license,
    this.sourceUrls,
  });

  factory WordMeaningResponse.fromJson(Map<String, dynamic> json) {
    return WordMeaningResponse(
      word: json['word'] as String?,
      phonetics: (json['phonetics'] as List?)
          ?.map((e) => Phonetic.fromJson(e as Map<String, dynamic>))
          .toList(),
      meanings: (json['meanings'] as List?)
          ?.map((e) => Meaning.fromJson(e as Map<String, dynamic>))
          .toList(),
      license: json['license'] != null
          ? License.fromJson(json['license'] as Map<String, dynamic>)
          : null,
      sourceUrls: (json['sourceUrls'] as List?)?.cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'word': word,
      'phonetics': phonetics?.map((e) => e.toJson()).toList(),
      'meanings': meanings?.map((e) => e.toJson()).toList(),
      'license': license?.toJson(),
      'sourceUrls': sourceUrls,
    };
  }
}

class Phonetic {
  final String? text;
  final String? audio;
  final String? sourceUrl;
  final License? license;

  Phonetic({
    this.text,
    this.audio,
    this.sourceUrl,
    this.license,
  });

  factory Phonetic.fromJson(Map<String, dynamic> json) {
    return Phonetic(
      text: json['text'] as String?,
      audio: json['audio'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
      license: json['license'] != null
          ? License.fromJson(json['license'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'audio': audio,
      'sourceUrl': sourceUrl,
      'license': license?.toJson(),
    };
  }
}

class License {
  final String? name;
  final String? url;

  License({
    this.name,
    this.url,
  });

  factory License.fromJson(Map<String, dynamic> json) {
    return License(
      name: json['name'] as String?,
      url: json['url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'url': url,
    };
  }
}

class Meaning {
  final String? partOfSpeech;
  final List<Definition>? definitions;
  final List<String>? synonyms;
  final List<String>? antonyms;

  Meaning({
    this.partOfSpeech,
    this.definitions,
    this.synonyms,
    this.antonyms,
  });

  factory Meaning.fromJson(Map<String, dynamic> json) {
    return Meaning(
      partOfSpeech: json['partOfSpeech'] as String?,
      definitions: (json['definitions'] as List?)
          ?.map((e) => Definition.fromJson(e as Map<String, dynamic>))
          .toList(),
      synonyms: (json['synonyms'] as List?)?.cast<String>(),
      antonyms: (json['antonyms'] as List?)?.cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'partOfSpeech': partOfSpeech,
      'definitions': definitions?.map((e) => e.toJson()).toList(),
      'synonyms': synonyms,
      'antonyms': antonyms,
    };
  }
}

class Definition {
  final String? definition;
  final String? example;
  final List<String>? synonyms;
  final List<String>? antonyms;

  Definition({
    this.definition,
    this.example,
    this.synonyms,
    this.antonyms,
  });

  factory Definition.fromJson(Map<String, dynamic> json) {
    return Definition(
      definition: json['definition'] as String?,
      example: json['example'] as String?,
      synonyms: (json['synonyms'] as List?)?.cast<String>(),
      antonyms: (json['antonyms'] as List?)?.cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'definition': definition,
      'example': example,
      'synonyms': synonyms,
      'antonyms': antonyms,
    };
  }
}

