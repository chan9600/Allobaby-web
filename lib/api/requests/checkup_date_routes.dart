import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class CheckupDateRoutes {


    static Future<APIResponse> getCheckupDates() async {

    final response = await newGetRequest("/pregnancy/getcheckupdates");

    return response;

  }

}