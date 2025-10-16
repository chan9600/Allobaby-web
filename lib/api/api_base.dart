import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:localstorage/localstorage.dart';
import 'package:get/get.dart';
import 'package:savemom/api/api_routes.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/components/update_page.dart';
import 'package:savemom/components/update_required.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/controllers/nav_controller.dart';
import 'package:savemom/features/signin/Signin.dart';
import 'package:savemom/features/signin/controller/signup_controller.dart';





  dynamic getJwt() {
    final userJwt = localStorage.getItem("jwt");
    return userJwt;
  }


 Map<String, String> getHeaders() {
  var headers = {"Authorization":"Bearer savemoms_2025_@"};
  String? jwt =  localStorage.getItem("jwt");
  if(jwt!=null){
    headers["Authorization"] = "Bearer $jwt";
  }
  return headers;
}



Future<bool> refreshToken() async {
  final url = Uri.parse( ("${Get.find<Apiroutes>().baseUrl}/auth/refresh") ); 

  try {
    dynamic h = getHeaders();
    String? cookie = localStorage.getItem("refresh");
    final response = await http.post(url,
    headers: {
      "Content-Type": "application/json",
      "Cookie": "refresh=${cookie ?? "none"}",
      ...h
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      saveData("refresponse", response.body);

      print(data);

      final reset = data["reset"];

      if(!data["valid"]){
        localStorage.clear();
        showInvalidSession();

        return false;

      }


      if(reset){

        localStorage.setItem("jwt", data["jwt"]);

        
        return true;

      }
    } 
    else if (response.statusCode == 403) {

      print("User Not Found");

      try {
        Get.find<MainController>().timer?.cancel();
      } catch (e) {
        
      }


      showInvalidSession();

      return false;



    }
    else {
      print("------------------------------------------------------------");
      print('Failed to load data. Status code: ${response.statusCode}');
      print(response.body);
      print("------------------------------------------------------------");

            try {
        Get.find<MainController>().timer?.cancel();
      } catch (e) {
        
      }
      
       showNoInternetDialog();

       return false;
      throw "failed";

    }
  } catch (e) {

    final d = getData("refresponse");

    print("resp : $d");

    if(d!=null){
      // return d;
      return true;
    }

    print(e);
     showNoInternetDialog();
     return false;
    throw "failed";
  }

  return false;
}


void showNoInternetDialog() {
  Get.dialog(
    barrierDismissible: false,
    Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child:  Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
             Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.signal_wifi_off,
                  color: Colors.red,
                  size: 28,
                ),
                SizedBox(width: 10),
                Text(
                  'No Internet!'.tr,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Please check your internet connection and try again.'.tr,
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            // ElevatedButton(
            //   onPressed: () => Get.back(),
            //   child: const Text(
            //     'OK',
            //     style: TextStyle(fontSize: 16),
            //   ),
            // ),
          ],
        ),
      ),
    ),
  );
}




void saveData(String key, dynamic value){
  // print("saved :: $key :: $value");
  localStorage.setItem(key, value);


}

dynamic getData(String key){

  final val = localStorage.getItem(key);

  // print("got ** $val");

  if(val!=null){
  final data = jsonDecode(val);

    return data;
  }else{
    return null;
  }
}


void showInvalidSession() {

      Get.dialog(AlertDialog(
      title: Text("Invalid Session".tr),
      content: Text("Your session is invalid. Please log in again".tr),
      actions: [
        TextButton.icon(onPressed: () async {

        await Get.delete<MainController>();
        await Get.delete<Signupcontroller>();

        // await Get.delete<Usercontroller>();
        await Get.delete<NavController>(force: true);

        localStorage.clear();
        

        Get.offAll(()=> Signinview());
        Get.snackbar("Logout Successful".tr, "",snackPosition: SnackPosition.BOTTOM);

        }, icon: const Icon(Icons.check),
        label: Text("Login".tr),
        )
      ],
    ));
}



Future<APIResponse> newPostRequest(str,data) async {
  final url = Uri.parse((Get.find<Apiroutes>().baseUrl+str)); 

  try {

    dynamic h = getHeaders();

    final response = await http.post(url,
    headers: {
      "Content-Type": "application/json",
      ...h
      },
    body: json.encode(data));

     final resdata = jsonDecode(response.body);

    if (response.statusCode == 200) {

      print(response.body);

      
      return APIResponse(success: true, map: resdata);
    }else if (response.statusCode==401){

            bool refresh = await refreshToken();

     if(refresh) {
        return await newPostRequest(str,data);
     }

        throw "Please Try Again";

    } else {
      // print("------------------------------------------------------------");
      // print('Failed to load data. Status code: ${response.statusCode}');
      print(response.body);
      // print("------------------------------------------------------------");
      return APIResponse(success: false, map: resdata);

    }
  } catch (e) {
      print(e);
      return APIResponse(success: false, map: {"detail":"Network Error"});
  }

  return APIResponse(success: true, map: data);
}

Future<APIResponse> newGetRequest(str) async {
  final url = Uri.parse(Get.find<Apiroutes>().baseUrl+str); 

  try {

    var headers = getHeaders();
    headers["app-version"] = Get.find<Apiroutes>().version.toString();

    final response = await http.get(url,
    headers: headers
    );

    if(response.statusCode==420){

      Get.dialog(UpdateRequiredDialog());

      return APIResponse(success: false, map: {"detail":"Update Required"});
    }

    if(response.statusCode==423){

      Get.offAll(UpdatePage());

      return APIResponse(success: false, map: {"detail":"Update Required"});
    }

    if (response.statusCode == 200) {
      final decoded = utf8.decode(response.bodyBytes);
      final data = json.decode(decoded);
      // final data = jsonDecode(response.body);
      // print('Response data: $data');
      saveData(str,decoded);

      return APIResponse(success: true, map: data);
    } else if (response.statusCode==401){

            bool refresh = await refreshToken();

     if(refresh) {
        return await newGetRequest(str);
     }

        throw "Please Try Again";

    } else {
      // print('Failed to load data. Status code: ${response.statusCode}');
      print(response.body);

      return APIResponse(success: false, map: response.body);
    }
  } catch (e) {
    // print('An error occurred: $e');
    final d = getData(str);
    if(d!=null){
    return APIResponse(success: true, map:getData(str));

    }

    print(e);
    return APIResponse(success: false, map: {"detail":"Network Error"}, networkError: true);
  }
}


Future<APIResponse> newDeleteRequest(str) async {
  final url = Uri.parse(Get.find<Apiroutes>().baseUrl+str); 

  try {

    final response = await http.delete(url,
    headers: getHeaders()
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('Response data: $data');
      return  APIResponse(success: true, map: data);

    }else if (response.statusCode==401){

            bool refresh = await refreshToken();

     if(refresh) {
        return await newDeleteRequest(str);
     }

        throw "Please Try Again";

    } else {
      print('Failed to load data. Status code: ${response.statusCode}');
      print(response.body);

      return APIResponse(success: false, map: jsonDecode(response.body));
    }
  } catch (e) {
    print('An error occurred: $e');
    return APIResponse(success: false, map: {"detail":"Network Error"});
  }
}


Future<APIResponse> newPutRequest (str,data) async {
  final url = Uri.parse((Get.find<Apiroutes>().baseUrl+str)); 

  try {

    dynamic h = getHeaders();

    final response = await http.put(url,
    headers: {
      "Content-Type": "application/json",
      ...h
      },
    body: json.encode(data));

      print(response.body);


     final resdata = jsonDecode(response.body);

    if (response.statusCode == 200) {


      
      return APIResponse(success: true, map: resdata);
    }else if (response.statusCode==401){

            bool refresh = await refreshToken();

     if(refresh) {
        return await newPostRequest(str,data);
     }

        throw "Please Try Again";

    } else {
      // print("------------------------------------------------------------");
      // print('Failed to load data. Status code: ${response.statusCode}');
      print(response.body);
      // print("------------------------------------------------------------");
      return APIResponse(success: false, map: resdata);

    }
  } catch (e) {
      print(e);
      return APIResponse(success: false, map: {"detail":"Network Error"});
  }
}


Future<APIResponse> newPatchRequest(str,data) async {
  final url = Uri.parse((Get.find<Apiroutes>().baseUrl+str)); 

  try {

    dynamic h = getHeaders();

    final response = await http.patch(url,
    headers: {
      "Content-Type": "application/json",
      ...h
      },
    body: json.encode(data));

     final resdata = jsonDecode(response.body);

    if (response.statusCode == 200) {

      print(response.body);

      
      return APIResponse(success: true, map: resdata);
    }else if (response.statusCode==401){

            bool refresh = await refreshToken();

     if(refresh) {
        return await newPostRequest(str,data);
     }

        throw "Please Try Again";

    } else {
      // print("------------------------------------------------------------");
      // print('Failed to load data. Status code: ${response.statusCode}');
      print(response.body);
      // print("------------------------------------------------------------");
      return APIResponse(success: false, map: resdata);

    }
  } catch (e) {
      print(e);
      return APIResponse(success: false, map: {"detail":"Network Error"});
  }

  return APIResponse(success: true, map: data);
}


