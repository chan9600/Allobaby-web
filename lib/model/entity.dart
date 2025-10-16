class Entity {
  String id;
  String name;
  String? image;

  Entity({required this.id, required this.name, this.image});

  factory Entity.fromJson(Map<String, dynamic> json) {
    return Entity(
      id: json['id'],
      name: json['name'],
      image: json['image'],
    );

  }

  static List<Entity> fromJsonArray(list){
    return List<Entity>.from(list.map((item) => Entity.fromJson(item)));
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['image'] = image;
    return data;
  }
}