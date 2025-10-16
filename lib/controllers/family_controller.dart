

import 'package:get/get.dart';
import 'package:savemom/api/requests/familyApi.dart';
import 'package:savemom/model/family_data.dart';

class FamilyController extends GetxController {

  FamilyData? familyData;


  Future<FamilyData?> getMyFamily() async {

    if(familyData!=null) return familyData;

    final response = await fetchFamily();

    return response;
  }


  Future<FamilyData?> fetchFamily() async {



    final response = await Familyapi.getMyFamily();

    if (response.success) {
      familyData = FamilyData.fromJson(response.item);
      update();
    } else {
      familyData = null;
    }

    return familyData;

  }

  void refreshFamilyData() {
    getMyFamily();
  }

  void updateFamilyData(FamilyData? data) {
    familyData = data;
    update();
  }

 

}