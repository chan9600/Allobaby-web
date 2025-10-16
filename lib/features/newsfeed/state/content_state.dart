

import 'package:get/get.dart';
import 'package:savemom/api/requests/ContentApi.dart';
import 'package:savemom/model/home_content.dart';

class ContentState extends GetxController {
        List<HomeContent>? newsFeed;
    // int cur

    Future<void> fetchNewsFeed () async {
      newsFeed = await Contentapi.getHomeContents();
      print("Fetched news feed with ${newsFeed?.length} items.");
      update();
    }

    void refreshNewsFeed() {
      fetchNewsFeed();
    } 

    @override
    void onInit() {
      super.onInit();
      refreshNewsFeed(); 
    }
}