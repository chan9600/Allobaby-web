

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class MedicineApi {


  static Future<APIResponse> createPrescription(data) async{


    final req = await newPostRequest("/prescription/create", data);

    return req;

  }

}