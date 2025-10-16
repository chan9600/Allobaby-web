import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class Dailyapi {


  static Future<APIResponse> addScreeningData(Map<String, dynamic> data) async {

    final req = await newPostRequest("/daily/activity", data);

    return req;


  }


    static Future<APIResponse> getDailyActivity(String userId , String date) async {

    final req = await newGetRequest("/daily/get_activity?user_id=$userId&date=$date");

    return req;


  }


      static Future<APIResponse> getLastActivity() async {

    final req = await newGetRequest("/daily/getlastactivity");


    return req;


  }

  static Future<APIResponse> createDailyVital(Map<String, dynamic> data) async {
    final req = await newPostRequest("/daily/vitals", data);
    return req;
  }

    static Future<APIResponse> getVitalByDate(String userId, String date) async {
    final req = await newGetRequest("/daily/vitals/$userId/$date");
    return req;
  }
}