

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/model/hospital.dart';
import 'package:savemom/model/recent_user.dart';

class HospitalApi {


 static Future<APIResponse> getHospitals() async {

    final req = await newGetRequest("/hospital/get");

    return req;

  }



 static Future<APIResponse> getMyHopital() async {

    final req = await newGetRequest("/hospital/getmyhospital");

    return req;

  }


          static Future<List<HospitalModel>> getHospitalsPaginated(page,search,[limit])async{
          // "/user/list_all_users"
        String url = "/hospital/get?page=$page";

        if(search!=null){
          url+="&search=$search";
        }

        if(limit!=null){
          url+="&limit=$limit";
        }

    var req = await newGetRequest(url);
    if(!req.success) return [];

            List<HospitalModel> data = [];
        req.items.forEach((v) {
          data.add(HospitalModel.fromJson(v));
        });
    return data;
  }

  static Future<APIResponse> changeHospital(hospitalId) async {

    


    final req = await newPostRequest("/hospital/change_hospital",
    {
      "userId" : Userapi.getUserID(),
      "hospitalId" : hospitalId,
    });



 

    return req;
  }


      static Future<APIResponse> getHealthWorkersPaginated(String? hospitalId, page,search) async {
    String query = "/hospital/healthworker/paginated/$hospitalId?page=$page";

    if(search!=null){
      query += "&search=$search";
    }

    final req = await newGetRequest(query);

    return req;

  }

}