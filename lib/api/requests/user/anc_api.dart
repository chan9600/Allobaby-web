

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class AncApi {


Future<APIResponse> updateANC(String ancId,DateTime? date, DateTime? completedData) async{

  Map<String, dynamic> data = {
    "date": date?.toIso8601String(),
    "completedDate": completedData?.toIso8601String(),
  };

  final req = await newPatchRequest("/anc/checkup/$ancId", data);

  return req;
}


}