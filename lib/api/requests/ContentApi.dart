

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

import 'package:savemom/model/home_content.dart';

class Contentapi {


    static Future<APIResponse> getContentTypes() async{
    var req = await newGetRequest("/content/get-content-type");
    return req;
  }

      static Future<APIResponse> createContent(data) async{

        // print("-----------");
    var req = await newPostRequest("/content/create-content",data);
    return req;
  }

  static Future<List<HomeContent>> getHomeContents()async{
    var req = await newGetRequest("/content/getnewsfeed");

    // print(req.items);

    List<HomeContent> ls = [];


    for (var i in req.items){

      ls.add(HomeContent.fromJson(i));
    }
    return ls;
  }


    static Future<List<HomeContent>> getById(id)async{
    var req = await newGetRequest("/content/get?id=$id");

    // print(req.items);

    List<HomeContent> ls = [];



    for (var i in req.items){
      ls.add(HomeContent.fromJson(i));
    }
    return ls;
  }


      static Future<List<HomeContent>> getReels()async{
    var req = await newGetRequest("/content/get-reels");

    // print(req.items);

    List<HomeContent> ls = [];



    for (var i in req.items){
      ls.add(HomeContent.fromJson(i));
    }
    return ls;
  }

      static Future<APIResponse> getMyContent()async{
    var req = await newGetRequest("/content/getmycontents");

    return req;
    }


           static Future <APIResponse> increaseViewCount(id)async{
        var req = await newPatchRequest("/content/${id.toString()}/increase-view-count",{});

        return req;
       }
  
  
       static Future <APIResponse> increaseLikeCount(id)async{
        var req = await newPatchRequest("/content/$id/Add-like",{});

        return req;
       }

             static Future<List<HomeContent>> getStatus()async{
    var req = await newGetRequest("/content/getstatus");

    // print(req.items);

    List<HomeContent> ls = [];


    for (var i in req.items){

      ls.add(HomeContent.fromJson(i));
    }
    return ls;
  }

  
}