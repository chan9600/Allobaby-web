import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/instance_manager.dart';
import 'package:get/utils.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/actions/allobot_new.dart';



class SuggestedTopicsScreen extends StatelessWidget {

  Function fn;


  SuggestedTopicsScreen({required this.fn});

  final List<Map<String, String>> topics = [
    {
      'title': 'Pregnancy\nHealth Tips'.tr,
      'tag': 'Most Relevant'.tr,
      'image': 'assets/allobot/pregnantmother.jpg',
    },
    {
      'title': 'Baby Care'.tr,
      'tag': 'Most Recent'.tr,
      'image': 'assets/allobot/baby.jpg',
    },
  ];

  final List<String> options = [
    'Dealing with anxiety'.tr,
    'Postpartum Recovery'.tr,
    'Iron/Calcium'.tr,
  ];

String getTimeBasedGreeting() {
  final now = DateTime.now();
  final hour = now.hour;
  
  if (hour >= 5 && hour < 12) {
    return "Good Morning";
  } else if (hour >= 12 && hour < 17) {
    return "Good Afternoon";
  } else if (hour >= 17 && hour < 21) {
    return "Good Evening";
  } else {
    return "Good Night";
  }
}
@override
Widget build(BuildContext context) {
  final pageController = PageController(viewportFraction: 0.85);
  final Color primaryColor = Theme.of(context).primaryColor;

  return Expanded(
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [





          


          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
          SizedBox(width: 20,),

          Text("Hello ".tr,
          style: TextStyle(fontSize: 35),
          ),

          Expanded(
            child: Text(Get.find<MainController>().name.text.tr,
            style: TextStyle(fontSize: 35,fontWeight: FontWeight.w600,
            color: primaryColor,
            overflow: TextOverflow.ellipsis,
            ),
            ),
          ),



            ],
          ),

          SizedBox(height: 10,),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
          SizedBox(width: 20,),

          Text(getTimeBasedGreeting().tr,
          style: TextStyle(fontSize: 30),
          ),

          // Text(Get.find<MainController>().name.text,
          // style: TextStyle(fontSize: 40,fontWeight: FontWeight.w600,
          // color: primaryColor
          // ),
          // ),



            ],
          ),


          // SizedBox(height: 20,),

                      Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Get Started,".tr,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                   Text(
                    "How can I help you today?".tr,
                    style: TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                ],
              ),
            ),


          // Carousel Section
          Expanded(
            child: PageView.builder(
              padEnds: false,
              controller: pageController,
            
              itemCount: topics.length,
              itemBuilder: (context, index) {
                final topic = topics[index];
                return Padding(
                  padding: EdgeInsets.only(
                    left: index == 0 ? 0 : 12,
                    right: 12,
                  ),
                  child: GestureDetector(
                    onTap: () => fn(topic["title"]),
                    child: TopicCard(
                      title: topic['title']!,
                      tag: topic['tag']!,
                      imageUrl: topic['image']!,
                    ),
                  ),
                );
              },
            ),
          ),
          
          SizedBox(height: 24),

          // Horizontal Chips Section
          // SingleChildScrollView(
          //   scrollDirection: Axis.horizontal,
          //   child: Row(
          //     children: options
          //         .map(
          //           (option) => GestureDetector(
          //             onTap: () => fn(option),
          //             child: Padding(
          //               padding: const EdgeInsets.only(right: 8.0),
          //               child: Chip(
          //                 label: Text(
          //                   option,
          //                   style: TextStyle(fontSize: 12, color: Colors.white),
          //                 ),
          //                 backgroundColor: primaryColor,
          //                 shape: StadiumBorder(),
          //                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          //               ),
          //             ),
          //           ),
          //         )
          //         .toList(),
          //   ),
          // ),

          emojiSelectorallobot()
        ],
      ),
    ),
  );
}


}


class TopicCard extends StatelessWidget {
  final String title;
  final String tag;
  final String imageUrl;

  const TopicCard({
    Key? key,
    required this.title,
    required this.tag,
    required this.imageUrl,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(right: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Use Image.asset for background image
          ColorFiltered(
            colorFilter: ColorFilter.mode(Colors.black.withValues( alpha: 0.3), BlendMode.darken),
            child: Image.asset(
              imageUrl,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            child: GestureDetector(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(tag.tr, style: TextStyle(color: Colors.white, fontSize: 12)),
              ),
            ),
          ),
          Positioned(
            bottom: 24,
            left: 16,
            child: Text(
              title.tr,
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
            ),
          ),
          Positioned(
            bottom: 16,
            right: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }
}
