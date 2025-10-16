
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/ContentApi.dart';
import 'package:savemom/controllers/config_controller.dart';
import 'package:savemom/features/awareness/StoryPlayer.dart';
import 'package:savemom/features/home/home.dart';
import 'package:savemom/model/home_content.dart';

class Awareness extends StatefulWidget {
  const Awareness({super.key});

  @override
  State<Awareness> createState() => _AwarenessState();
}

class _AwarenessState extends State<Awareness> {
  late PageController _pageViewController;

  @override
  void initState() {
    super.initState();
    _pageViewController = PageController();
  }

  @override
  void dispose() {
    _pageViewController.dispose();
    super.dispose();
  }


  ConfigController controller = Get.find<ConfigController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: Colors.black,

      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        backgroundColor: Colors.black,
        title: Text("Awareness".tr,style: TextStyle(color: Colors.white),),
      ),
 
      body:
      controller.awarenessId== null ?
      CircularProgressIndicator()
      :
       FutureBuilder<List<HomeContent>>(
        future: 
        Contentapi.getReels(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final datas = snapshot.data;

            final data = datas!.where((v) => v.videoUrl !=null).toList();


            if(data.isEmpty){


              return Container(
            color: Colors.black,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.video_library_outlined,
                    size: 48,
                    color: Colors.white.withOpacity(0.6),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Sorry No Awareness Post".tr,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          );



            }


            return Stack(
              children: [
                // PageView
                PageView.builder(
                  itemCount: data.length,
                  controller: _pageViewController,
                  scrollDirection: Axis.vertical, // Optional: Make it scroll vertically like TikTok
                  itemBuilder: (context, index) => GestureDetector(
                    onTap: () {
                      _pageViewController.nextPage(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.linear,
                      );
                    },
                    child: Storyplayer(
                      url: data[index].videoUrl ?? "",
                      title: data[index].title,
                      description: data[index].description,
                      content: data[index],
                    ),
                  ),
                ),


                


              ],
            );
          }
          return Center(child: Text("Fetching Videos".tr,
          style: TextStyle(color: Colors.white),
          ));

          
        },
      ),
    );
  }
}