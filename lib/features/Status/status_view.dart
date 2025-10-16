// status_view_page.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/get_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

import 'package:savemom/api/requests/ContentApi.dart';
import 'package:savemom/features/Status/status.dart';
import 'package:savemom/features/newsfeed/components/action_bar.dart';


class StatusViewPage extends StatefulWidget {
  final int initialIndex;

  const StatusViewPage({
    super.key,
    required this.initialIndex,
  });

  @override
  _StatusViewPageState createState() => _StatusViewPageState();
}

class _StatusViewPageState extends State<StatusViewPage> {
  late PageController _pageController;
  late int _currentIndex;


  StatusController controller = Get.put(StatusController());


  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
    Contentapi.increaseViewCount(controller.ls[widget.initialIndex].id);

  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      // appBar: AppBar(
      //   backgroundColor: Colors.black,
      //   elevation: 0,
      //   leading: IconButton(
      //     icon: const Icon(Icons.arrow_back, color: Colors.white),
      //     onPressed: () => Navigator.pop(context),
      //   ),
      //   title: Text(
      //     'Status'.tr,
      //     style: const TextStyle(color: Colors.white),
      //   ),
      // ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: controller.ls.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final status = controller.ls[index];
          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                    height: Get.height,
                  child: Column(
                    children: [
                       AppBar(
                        backgroundColor: Colors.black,
                        elevation: 0,
                        leading: IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        title: Text(
                          'Status'.tr,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Row(
                          children: List.generate(
                            controller.ls.length,
                            (i) => Expanded(
                              child: Container(
                                height: 2,
                                margin: const EdgeInsets.symmetric(horizontal: 2),
                                decoration: BoxDecoration(
                                  color: i <= _currentIndex ? Colors.white : Colors.grey[700],
                                  borderRadius: BorderRadius.circular(1),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      
                  
                  
                      // Main content - status image
                      Expanded(
                        child: GestureDetector(
                          onTapDown: (details) {
                            // Detect left/right side tap to navigate between statuses
                            final screenWidth = MediaQuery.of(context).size.width;
                            if (details.globalPosition.dx < screenWidth / 2) {
                              // Left side tap - go to previous status
                              if (_currentIndex > 0) {
                                _pageController.previousPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOut,
                                );
                              }
                            } else {
                              // Right side tap - go to next status
                              if (_currentIndex < controller.ls.length - 1) {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOut,
                                );
                              }
                            }
                          },
                          child: Center(
                            child: CachedNetworkImage(
                              imageUrl: 
                              status.imageUrl??"",
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                      
                      // Status title at the bottom
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        color: Colors.black,
                        child: Text(
                          status.title.tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),

                  SizedBox(
                  width: Get.width,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Center(
                      child: ActionBar (
                        content: status,  
                        likeCount: status.likeCount,
                        viewCount: status.viewCount,
                        id: status.id,
                        shareCount: 15,
                        commentCount: 8,
                        actions: [
                          if(status.actions!=null)
                            status.actions[0]
                        ],
                      ),
                    ),
                  ),
                ),

                SizedBox(
                  height: Get.bottomBarHeight,
                )
                    ],
                  ),
                ),
                              Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        color: Colors.black,
                        child: Text(
                          status.description.tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),


                //       SizedBox(
                //   width: Get.width,
                //   child: Padding(
                //     padding: const EdgeInsets.symmetric(horizontal: 15),
                //     child: Center(
                //       child: ActionBar (
                //         content: status,  
                //         likeCount: status.likeCount,
                //         viewCount: status.viewCount,
                //         id: status.id,
                //         shareCount: 15,
                //         commentCount: 8,
                //         actions: [
                //           if(status.actions!=null)
                //             status.actions[0]
                //         ],
                //       ),
                //     ),
                //   ),
                // ),




                      SizedBox(height: 50,)
              ],
            ),
          );
        },
      ),
    );
  }
}