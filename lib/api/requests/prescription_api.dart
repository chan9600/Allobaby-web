

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class PrescriptionApi {

  Future<void> addPrescription(String userId, String prescriptionData) async {
  }

  static Future<APIResponse> getPrescriptions(String userId) async {
   final req = await newGetRequest("/prescription/getall?user_id=$userId");
    return req;
  }

    static Future<APIResponse> getPrescription(String prescriptionId) async {
   final req = await newGetRequest("/prescription/get/$prescriptionId");
    return req;
  }


  static Future<APIResponse> deletePrescription(String prescriptionId) async {
   return await newDeleteRequest("/prescription/delete/$prescriptionId");
  }

}