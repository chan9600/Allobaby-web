
import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class Babycryapi {


  static Future<APIResponse> addBabyCry(String text, String audioLink, bool cryDetected) async {
      final req = await newPostRequest("/cry/create",{
        "audioLink":audioLink,
        "text":text,
        "cryDetected": cryDetected
      });
      return req;
}


  static Future<APIResponse> getcrys() async {
      final req = await newGetRequest("/cry/getall");
      return req;
}

  static Future<APIResponse> saveCry(id, save) async {
      final req = await newPutRequest("/cry/update",{
        "id" : id,
        "save" : save
      });
      return req;
}

      static Future<APIResponse> deleteCry(dynamic id) async {

    final req = await newDeleteRequest("/cry/delete?id=${id.toString()}");
    return req; 

  }



}