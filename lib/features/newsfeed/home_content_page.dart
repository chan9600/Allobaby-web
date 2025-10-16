import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:intl/intl.dart';

import 'package:savemom/api/requests/ContentApi.dart';
import 'package:savemom/features/Status/status.dart';



import 'package:flutter_tts/flutter_tts.dart';
import 'package:savemom/features/newsfeed/components/action_bar.dart';
import 'package:savemom/model/home_content.dart'; 

class ContentFullView extends StatefulWidget {
   HomeContent content; 

   ContentFullView({super.key, required this.content});

  @override
  State<ContentFullView> createState() => _ContentFullViewState();
}

class _ContentFullViewState extends State<ContentFullView> {
  PageController pageController = PageController();
  FlutterTts flutterTts = FlutterTts();
  bool isSpeaking = false;

  @override
  void initState() {
    super.initState();

    Contentapi.increaseViewCount(widget.content.id).then((response) {
      if(response.success){
        widget.content.viewCount = widget.content.viewCount + 1;
      }
    });
  }





  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    
    return PageView(
      controller: pageController,
      children: [
        Scaffold(
          body: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 300.0,
                    floating: false,
                    pinned: true,
                    leading: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: Icon(Icons.arrow_back, color: primaryColor),
                          padding: EdgeInsets.zero,
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ),
                    // Add TTS button to the app bar
                    actions: [],
                    flexibleSpace: FlexibleSpaceBar(
                      background: false
                          ? Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(
                                  widget.content.imageUrl ?? 'https://via.placeholder.com/800x600',
                                  fit: BoxFit.cover,
                                ),
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: primaryColor.withOpacity(0.8),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.play_arrow,
                                      color: Colors.white,
                                      size: 40,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ClipRRect(
                              borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(20),
                                bottomRight: Radius.circular(20),
                              ),
                              child: CachedNetworkImage(
                                imageUrl: 
                                  widget.content.imageUrl ?? 'https://via.placeholder.com/800x600',
                                  fit: BoxFit.cover,
                              ),
                            ),
                    ),
                  ),
                  
                  // Content type badge
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Align(
                            alignment: Alignment.topLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.7),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                widget.content.contentType.tr,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),

                    
              
                        ],
                      ),
                    ),
                  ),
                  
                  // Title
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        widget.content.title.tr,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  
                  // Date
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                            Icon(Icons.remove_red_eye, size: 14,),
                            SizedBox(width: 7,),
                            Text(
                            "${widget.content.viewCount.toString()} Views".tr,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),

                          SizedBox(width: 10,),


                          Text(
                            DateFormat("dd MMMM yyyy").format(DateTime.parse(widget.content.createdAt)),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),



                        ],
                      ),
                    ),
                  ),
                  
                  // Description with added bottom padding for TTS button
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 140), // Added extra bottom padding
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.content.description.tr,
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.6,
                              color: Colors.grey[800],
                            ),
                          ),
                          SizedBox(height: 130,)
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              
              Positioned(
                bottom: 10,
                child: 
                SizedBox(
                  width: Get.width,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Center(
                      child: ActionBar(
                        content: widget.content,  
                        likeCount: widget.content.likeCount,
                        viewCount: widget.content.viewCount,
                        id: widget.content.id,
                        shareCount: 15,
                        commentCount: 8,
                        actions: [
                          if(widget.content.actions!=null)
                            widget.content.actions[0]
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              

            ],
          ),
        ),
        // StatusPage()
      ],
    );
  }
}