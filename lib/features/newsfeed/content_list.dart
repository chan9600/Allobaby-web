

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/newsfeed/components/banner_card.dart';
import 'package:savemom/features/newsfeed/components/liveavatar_card.dart';
import 'package:savemom/features/newsfeed/state/content_state.dart';
import 'package:savemom/features/newsfeed/components/avatar_card.dart';
import 'package:savemom/features/newsfeed/home_content_page.dart';
import 'package:savemom/model/home_content.dart';

class ContentList extends StatelessWidget {
  const ContentList({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    var width=MediaQuery.of(context).size.width;

    return 
                
            GetBuilder<ContentState>(

              builder: (controller) {
                final newsFeed = controller.newsFeed;
            
                if (newsFeed == null) {
                  // Show loading
                  return Center(
                    child: CircularProgressIndicator(
            color: primaryColor,
                    ),
                  );
                } else if (newsFeed.isEmpty) {
                  // Show no news state
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_off_outlined, size: 48, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No news'.tr,
                          style: TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'You are all caught up!'.tr,
                          style: TextStyle(fontSize: 15, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  );
                } else {
                  // Show content list
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: newsFeed.length,
                    itemBuilder: (context, index) {
            final item = newsFeed[index];
            return _buildNewsCard(item, primaryColor, Colors.black, context,width);
                    },
                  );
                }
              },
            );
            
                  
  }

    Widget _buildNewsCard(HomeContent item, Color primaryColor, Color textColor, BuildContext context,double width) {
    return GestureDetector(
      onTap:width<600? () {
        print(item.viewType);
        Get.to(() => ContentFullView(content: item));
      }:(){
    final mainController = Get.find<MainController>();
      final fullView = ContentFullView(content: item);
      mainController.openEndDrawerWith(fullView);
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
        item.viewType=="banner" ?
        AvatarCard(item: item,primaryColor: primaryColor, textColor: textColor):
        item.viewType=="avatar" ?
        BannerCard(item: item,primaryColor: primaryColor, textColor: textColor):
        item.viewType=="live" ?
        // BannerCard(item: item,primaryColor: primaryColor, textColor: textColor): Container()
        LiveAvatarCard(imageUrl: item.imageUrl??"", title: item.title, item:item ):Container()
      )
    );
  }


}