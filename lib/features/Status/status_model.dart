// status_model.dart
class Status {
  final String id;
  final String title;
  final String image;
  final String source;
  final DateTime date;

  Status({
    required this.id,
    required this.title,
    required this.image,
    required this.source,
    required this.date,
  });

  // Convert Status to Map for storing locally if needed
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'image': image,
      'source': source,
      'date': date.toIso8601String(),
    };
  }

  // Create Status from Map when retrieving data
  factory Status.fromMap(Map<String, dynamic> map) {
    return Status(
      id: map['id'],
      title: map['title'],
      image: map['image'],
      source: map['source'],
      date: DateTime.parse(map['date']),
    );
  }
}