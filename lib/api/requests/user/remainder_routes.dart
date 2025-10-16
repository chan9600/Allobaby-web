
import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class RemainderRoutes {

  static Future<APIResponse> getReminders(String userId) async {
    final response = await newGetRequest("/reminder/get/$userId");
    return response;
  }


  static Future<APIResponse> updateReminders(String reminderId,dynamic data) async {
    final response = await newPutRequest("/reminder/update/$reminderId", data);
    return response;
  }


}
