import 'package:savemom/model/recent_user.dart';

class FamilyData {
  final String id;
  final String? name;
  final String? code;
  final String? motherId;
  final String? fatherId;
  final String? createdBy;
  final DateTime? createdAt;
  final UserModel? mother;
  final UserModel? father;
  final List<UserModel>? users;

  FamilyData({
    required this.id,
    this.name,
    this.code,
    this.motherId,
    this.fatherId,
    this.createdBy,
    this.createdAt,
    this.mother,
    this.father,
    this.users,
  });

  factory FamilyData.fromJson(Map<String, dynamic> json) {
    return FamilyData(
      id: json['id'] as String,
      name: json['name'] as String?,
      code: json['code'] as String?,
      motherId: json['mother_id'] as String?,
      fatherId: json['father_id'] as String?,
      createdBy: json['created_by'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      mother: json['mother'] != null
          ? UserModel.fromJson(json['mother'])
          : null,
      father: json['father'] != null
          ? UserModel.fromJson(json['father'])
          : null,
      users: json['users'] != null ?
          (json['users'] as List)
              .map((user) => UserModel.fromJson(user))
              .toList()
          : null,
    );
  }

  static List<FamilyData> fromJsonArray(List<dynamic> jsonArray) {
    return jsonArray.map((json) => FamilyData.fromJson(json)).toList();
  }

}


