

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class Aiapi {

  static Future<APIResponse> getAIResponse(String input) async {

    final response = await newGetRequest("/ai/generate?prompt=$input");

    return response; 

  }

  static Future<APIResponse> askAllobot(String query) async {
    var req = await newPostRequest("/ai/ask-allobot",{
      "prompt": query
    });
    return req;
  }


}