

import 'package:localstorage/localstorage.dart';
import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/model/recent_user.dart';

class Userapi {

  static String? getUserID() {
    return localStorage.getItem("id");
  }


  static Future<APIResponse> getMe()async{
    var req = await newGetRequest("/user/me");
    print(req.item);
    return req;
  }

    static Future<APIResponse> getUser(id)async{
    var req = await newGetRequest("/user/get-user?id="+id);
    // print(req.item);
    return req;
  }


    static Future<APIResponse> loginUser(String input , String password)async{
    var req = await newPostRequest("/user/verify-user",{
      "input":input,
      "password":password,
      "type" : "com.savemom.starteradmin"
    });
    print(req.item);
    return req;
  }


    static Future<APIResponse> registerUser(data)async{
    var req = await newPostRequest("/register/user",data);
    return req;
  }


    static Future<APIResponse> updateUser(data)async{
    var req = await newPutRequest("/user/update-user",data);
    
    return req;
  }


  


      static Future<APIResponse> resetPassword(String currentPassword,
      String newPassword
      )async{
    var req = await newPostRequest("/user/reset-password",{
      "old_password" :currentPassword,
      "new_password" : newPassword
    });
    
    return req;
  }

    static Future<APIResponse> createUser(data)async{
    var req = await newPostRequest("/user/create-user",data);
    
    return req;
  }



   static Future<APIResponse> createMothers(data)async{
    var req = await newPostRequest("/user/create-user-mother", data);

    return req;
   }


    static Future<dynamic> registerFirebaseToken(data) async {
    var req = await newPostRequest("/register_token",data);

    return req;
  }



    static Future<APIResponse> getLoginHistory()async{
    var req = await newGetRequest("/user/loginhistory");
    print(req.items);
    return req;
  }


      static Future<APIResponse> getRecentlyAdded()async{
    var req = await newGetRequest("/user/get_recently_added");
    // print(req.items);
    return req;
  }

        static Future<APIResponse> listAllUsers()async{
          // "/user/list_all_users"
        final url = "/user/list_mothers";

    var req = await newGetRequest(url);
    print(req.items);
    return req;
  }


          static Future<List<UserModel>> listUsersPaginated(page,search)async{
          // "/user/list_all_users"
        String url = "/user/list_mothers?page=$page";

        if(search!=null){
          url+="&search=$search";
        }

    var req = await newGetRequest(url);
    if(!req.success) return [];

            List<UserModel> data = [];
        req.items.forEach((v) {
          data.add(UserModel.fromJson(v));
        });
    return data;
  }


          static Future<APIResponse> createNewUser(data)async{
    var req = await newPostRequest("/user/create-user-new",data);
    // print(req.items);
    return req;
  }


  static Future<APIResponse> getPregnantMothers()async{


    var req = await newGetRequest("/user/is_pregnant");
    print(req.items);
    return req;
  }


    static Future<APIResponse> checkPhone(phone)async{
    var req = await newPostRequest("/user/check/$phone",{});
    return req;
  }

      static Future<APIResponse> getDefaultDoctor(hospitalid)async{
    var req = await newGetRequest("/hospital/defaultdoctor/$hospitalid");
    return req;
  }


        static Future<APIResponse> getDefaultHealthworker(hospitalid)async{
    var req = await newGetRequest("/hospital/defaultheathworker/$hospitalid");
    return req;
  }


        static Future<APIResponse> getDefaultNurse(hospitalid)async{
    var req = await newGetRequest("/hospital/defaultNurse/$hospitalid");
    return req;
  }

  static Future<APIResponse> getImportantRemainders()async{
    var req = await newGetRequest("/user/important-reminders");
    return req;
  }


  static Future<APIResponse> checkUserPasswordExists()async{
    var req = await newGetRequest("/user/check-password-exists");
    return req;
  }

      static Future<APIResponse> updateLMPDate(DateTime lmpDate, String cycleType)async{
    var req = await newPostRequest("/user/update-lmp",{
      "lmpDate": lmpDate.toIso8601String(),
      "cycleType": cycleType
    });

    return req;
  }

  static Future<APIResponse> getDailySummary() async {
    var req = await newGetRequest("/user/daily-summary");
    return req;
  }

  
  
}