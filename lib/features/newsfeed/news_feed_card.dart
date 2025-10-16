import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/controllers/config_controller.dart';
import 'package:savemom/features/newsfeed/components/avatar_card.dart';
import 'package:savemom/features/newsfeed/components/banner_card.dart';
import 'package:savemom/features/newsfeed/home_content_page.dart';
import 'package:savemom/api/requests/ContentApi.dart';
import 'package:savemom/model/home_content.dart';
class NewsFeedCard extends StatelessWidget {
  const NewsFeedCard({super.key});

  @override
  Widget build(BuildContext context) {

    final Color primaryColor = Theme.of(context).primaryColor;

final Color textColor = Color(0xFF333333);
    return   FutureBuilder<List<HomeContent>>(
                  future: Contentapi.getById(Get.find<ConfigController>().newsfeedId!.value),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: primaryColor,
                        ),
                      );
                    } else if (snapshot.hasError) {
                
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline, size: 48, color: Colors.red),
                            SizedBox(height: 16),
                            Text(
                              'Error loading content'.tr,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                            SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                              ),
                              child: Text("Try Again".tr),
                            ),
                          ],
                        ),
                      );
                    } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      final contentItems = snapshot.data!;
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: contentItems.length,
                        itemBuilder: (context, index) {
                          final item = contentItems[index];
                          return _buildNewsCard(item, primaryColor, textColor, context);
                        },
                      );
                    } else {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.article_outlined, size: 48, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'No content available'.tr,
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                );
  }


    Widget _buildNewsCard(HomeContent item, Color primaryColor, Color textColor, BuildContext context) {
    return GestureDetector(
      onTap: () {
        print(item.viewType);
        Get.to(() => ContentFullView(content: item));
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: 
        item.viewType=="avatar" ?
        AvatarCard(item: item,primaryColor: primaryColor, textColor: textColor):
        item.viewType=="banner" ?
        BannerCard(item: item,primaryColor: primaryColor, textColor: textColor): Container()
        
      
      ),
    );
  }


}

