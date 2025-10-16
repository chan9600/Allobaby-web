
class HomeContent {
  final String title;
  final int id;
  final String description;
  final String? imageUrl;
  final String? videoUrl;
  final String viewType;
  final String username;
  final String userimage;
  final String contentType;
  final String createdAt;
   int viewCount;
   int likeCount;

   dynamic actions;
  

  HomeContent({
    required this.title,
    required this.id,
    required this.description,
    this.imageUrl,
    required this.viewType,
    required this.username,
    required this.userimage,
    required this.contentType,
    required this.videoUrl,
    required this.createdAt,
    required this.viewCount,
    required this.likeCount,
    this.actions

  });

  factory HomeContent.fromJson(Map<String, dynamic> json) {



    return HomeContent(
      title: json['title'] as String,
      id : json["id"] as int,
      description: json['description'] as String,
      imageUrl: json['imageurl'] as String?,
      viewType: json['viewType'] as String,
      username: json["users"]?["name"] ?? "" ,
      userimage: json["users"]?["image"] ?? "",
      contentType: json["content_types"]?["contentType"] ?? "",
      videoUrl: json["videoUrl"] as String?,
      createdAt: json["createdAt"],
      viewCount: json["viewCount"]?? 0,
      likeCount: json["likeCount"]?? 0,
      actions:  json["actions"]

    );
  }
}