// ==========================================
// LECTURE MODEL (Safe & Error-Free Version)
// ==========================================
class LectureModel {
  final String id; // Firestore document id, needed for delete/favorite
  final String userId; // User identifier for scoping requests
  final String title;
  final String subject;
  final String explanation;
  final String formula;
  final List<String> notes;
  final List<String> keywords;
  final String image;
  final bool isFavorite; // Persisted favorite state

  // Dynamic fields from API or OCR processing
  final dynamic transcript; // Can be String OR List<Map<String, String>>
  final List<Map<String, String>> definitions;

  LectureModel({
    this.id = '',
    this.userId = '',
    required this.title,
    required this.subject,
    required this.explanation,
    required this.formula,
    required this.notes,
    required this.keywords,
    required this.image,
    this.isFavorite = false,
    this.transcript = '',
    this.definitions = const [],
  });

  String get summary => explanation;

  // API JSON parsing helper (Safe Version)
  factory LectureModel.fromJson(Map<String, dynamic> json, {String docId = '', String fallbackUserId = ''}) {
    return _parseLectureData(json, docId: docId, fallbackUserId: fallbackUserId);
  }

  // Firestore Map parsing helper (fromMap) (Safe Version)
  factory LectureModel.fromMap(Map<String, dynamic> map, {String docId = '', String fallbackUserId = ''}) {
    return _parseLectureData(map, docId: docId, fallbackUserId: fallbackUserId);
  }

  // Helper method to safely parse dynamic types and avoid TypeErrors
  static LectureModel _parseLectureData(Map<String, dynamic> map, {required String docId, required String fallbackUserId}) {
    // Safe Transcript Parsing (Handles both List and String without casting exceptions)
    dynamic rawTranscript = map['transcript'];
    if (rawTranscript is List) {
      rawTranscript = rawTranscript.map((e) {
        if (e is Map) {
          return {
            'speaker': e['speaker']?.toString() ?? e['s']?.toString() ?? 'Professor',
            'time': e['time']?.toString() ?? e['t']?.toString() ?? '0:00',
            'text': e['text']?.toString() ?? e['txt']?.toString() ?? '',
          };
        }
        return e.toString();
      }).toList();
    } else if (rawTranscript != null) {
      rawTranscript = rawTranscript.toString();
    } else {
      rawTranscript = '';
    }

    // Safe Definitions Parsing
    var rawDefs = map['definitions'];
    List<Map<String, String>> parsedDefs = [];
    if (rawDefs is List) {
      for (var d in rawDefs) {
        if (d is Map) {
          parsedDefs.add({
            'term': d['term']?.toString() ?? d['title']?.toString() ?? 'Term',
            'definition': d['definition']?.toString() ?? d['desc']?.toString() ?? '',
          });
        }
      }
    }

    return LectureModel(
      id: docId.isNotEmpty ? docId : (map['id']?.toString() ?? ''),
      userId: map['userId']?.toString() ?? fallbackUserId,
      title: map['title']?.toString() ?? 'Lecture Recording',
      subject: map['subject']?.toString() ?? 'General Studies',
      explanation: map['explanation']?.toString() ?? map['summary']?.toString() ?? '',
      formula: map['formula']?.toString() ?? '',
      image: map['image']?.toString() ?? map['audioUrl']?.toString() ?? 'assets/images/default.png',
      isFavorite: map['isFavorite'] == true,
      notes: map['notes'] != null ? List<String>.from(map['notes'].map((x) => x.toString())) : [],
      keywords: map['keywords'] != null ? List<String>.from(map['keywords'].map((x) => x.toString())) : [],
      transcript: rawTranscript,
      definitions: parsedDefs,
    );
  }

  // To Map / JSON helper (Firestore or API Syncing)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'subject': subject,
      'explanation': explanation,
      'formula': formula,
      'notes': notes,
      'keywords': keywords,
      'image': image,
      'isFavorite': isFavorite,
      'transcript': transcript,
      'definitions': definitions,
    };
  }

  // Helper to create a copy with updated fields
  LectureModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? subject,
    String? explanation,
    String? formula,
    List<String>? notes,
    List<String>? keywords,
    String? image,
    bool? isFavorite,
    dynamic transcript,
    List<Map<String, String>>? definitions,
  }) {
    return LectureModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      explanation: explanation ?? this.explanation,
      formula: formula ?? this.formula,
      notes: notes ?? this.notes,
      keywords: keywords ?? this.keywords,
      image: image ?? this.image,
      isFavorite: isFavorite ?? this.isFavorite,
      transcript: transcript ?? this.transcript,
      definitions: definitions ?? this.definitions,
    );
  }
}