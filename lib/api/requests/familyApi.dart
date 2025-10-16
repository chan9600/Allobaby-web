

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/response.dart';

class Familyapi {


static Future<APIResponse> getMyFamily () async {

  final req = await newGetRequest("/family/my");

  return req;

}

static Future<APIResponse> joinFamily (code) async {

  final req = await newPostRequest("/family/join", {
    "code": code
  });

  print(req.item);

  return req;

}


static Future<APIResponse> getFamilyRequest () async {
  final req = await newGetRequest("/family/familyrequests");
  return req;
}


static Future<APIResponse> acceptFamilyRequests(id) async {
  final req = await newPostRequest("/family/familyrequests/accept/$id", {
  });
  return req;
}

static Future<APIResponse> rejectFamilyRequests(id) async {
  final req = await newPostRequest("/family/familyrequests/reject/$id", {
  });
  return req;
}

 static Future<APIResponse> checkFamilyCode(String familyCode) async {
    final req = await newPostRequest("/family/info/bycode?code=$familyCode", {
      "familyCode": familyCode,
    });
    return req;
  }


  static Future<APIResponse> createFamily(String name) async {
    final req = await newPostRequest("/family/create", {
      "name": name,
      "fatherId": Userapi.getUserID()
    });
    return req;
  }


    static Future<APIResponse> createMother({
    required String name,
    required String phone,
    required String age,
    required String date,
    required String familyID,
    required int otpid,
    required String otp
  }) async {
    final req = await newPostRequest("/family/createmother", {
      "name": name,
      "phone": phone,
      "age": age,
      "date": date,
      "familyID": familyID,
      "otp": otp,
      "otpID": otpid,
    });
    return req;
  }


}