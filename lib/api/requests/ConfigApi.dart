

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class Configapi {


    static Future<APIResponse> getAIResponse() async {

    final response = await newGetRequest("/settings/app/com.savemom.allobaby");

    return response; 

  }


}