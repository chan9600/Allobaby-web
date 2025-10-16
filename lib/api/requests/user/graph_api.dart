

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class GraphApi {

  static Future<APIResponse> fetchWaterIntake(String user_id, [DateTime? fromDate, DateTime? toDate]) async {

    String query = "/graph/daily/$user_id/water_intake";
    if(fromDate!=null){

      query += "?fromDate=${fromDate.toIso8601String()}";
    }

    if(toDate != null) {
      if (fromDate != null) {
        query += "&";
      } else {
        query += "?";
      }
      query += "toDate=${toDate.toIso8601String()}";
    }

    final req = await newGetRequest(query);

    return req;
  }


    static Future<APIResponse> fetchSleepDuration(String user_id, [DateTime? fromDate, DateTime? toDate]) async {

    String query = "/graph/daily/$user_id/sleep_duration";
    if(fromDate!=null){

      query += "?fromDate=${fromDate.toIso8601String()}";
    }

    if(toDate != null) {
      if (fromDate != null) {
        query += "&";
      } else {
        query += "?";
      }
      query += "toDate=${toDate.toIso8601String()}";
    }

    final req = await newGetRequest(query);

    return req;
  }


  static Future<APIResponse> fetchVitals(String user_id, [DateTime? fromDate, DateTime? toDate]) async {

    String query = "/graph/vitals?user_id=$user_id";
    if(fromDate!=null){

      query += "&fromDate=${fromDate.toIso8601String()}";
    }

    if(toDate != null) {
 
      query += "&toDate=${toDate.toIso8601String()}";
    }

    final req = await newGetRequest(query);

    return req;
  }


    static Future<APIResponse> fetchDailyData(String user_id, [DateTime? fromDate, DateTime? toDate]) async {

    String query = "/graph/daily?user_id=$user_id";
    if(fromDate!=null){

      query += "&fromDate=${fromDate.toIso8601String()}";
    }

    if(toDate != null) {
 
      query += "&toDate=${toDate.toIso8601String()}";
    }

    final req = await newGetRequest(query);

    return req;
  }


      static Future<APIResponse> getVitalByFilter(String user_id,String mode, [DateTime? fromDate, DateTime? toDate]) async {

    String query = "/graph/vitals/$user_id?mode=$mode";
    if(fromDate!=null){

      query += "&fromDate=${fromDate.toIso8601String()}";
    }

    if(toDate != null) {
 
      query += "&toDate=${toDate.toIso8601String()}";
    }

    final req = await newGetRequest(query);

    return req;
  }


}