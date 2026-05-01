class MemoryItem {
  final int? id;
  final String title;
  final String imagePath;
  final String extractedText;
  final String category;
  final DateTime createdAt;

  MemoryItem({
    this.id,
    required this.title,
    required this.imagePath,
    required this.extractedText,
    required this.category,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'imagePath': imagePath,
      'extractedText': extractedText,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MemoryItem.fromMap(Map<String, dynamic> map) {
    return MemoryItem(
      id: map['id'],
      title: map['title'],
      imagePath: map['imagePath'],
      extractedText: map['extractedText'],
      category: map['category'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
