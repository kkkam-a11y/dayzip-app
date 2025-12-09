class DiaryEntry {
  final String id;
  final String userId;
  final DateTime date;
  final String content;
  final List<String> imageUrls;
  final String emotion; // 'happy', 'sad', etc.
  final Map<String, dynamic> metaData; // 위치, 날씨 등

  DiaryEntry({
    required this.id,
    required this.userId,
    required this.date,
    required this.content,
    required this.imageUrls,
    required this.emotion,
    required this.metaData,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'date': date.toIso8601String(),
      'content': content,
      'imageUrls': imageUrls,
      'emotion': emotion,
      'metaData': metaData,
    };
  }

  // 수정됨: id를 파라미터로 받음
  factory DiaryEntry.fromMap(Map<String, dynamic> map, String docId) {
    return DiaryEntry(
      id: docId, // Firestore 문서 ID 사용
      userId: map['userId'] ?? '',
      date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
      content: map['content'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      emotion: map['emotion'] ?? 'neutral',
      metaData: Map<String, dynamic>.from(map['metaData'] ?? {}),
    );
  }
}
