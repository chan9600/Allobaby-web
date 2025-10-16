import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/familyApi.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/components/father_mother_view.dart';
import 'package:savemom/controllers/family_controller.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/model/family_data.dart';
import 'package:savemom/model/recent_user.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ParentView extends StatelessWidget {

  const ParentView({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FamilyData?>(
          future: Get.put(FamilyController()).getMyFamily(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {

              return Skeletonizer(
                enabled: true,
                child: FatherMotherView(father: UserModel.fromJson({"id":"","name":"","image":""}), mother: null));
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'.tr));
            } else {
        
              final data  = snapshot.data;
              // final data = null;
              if (data == null || data.mother == null) {

                UserModel me = UserModel(
                  id: Get.find<MainController>().name.text,
                  name: Get.find<MainController>().name.text,
                  email: Get.find<MainController>().email.text,
                  phone: Get.find<MainController>().phone.text,
                  image: Get.find<MainController>().image
                );

                if(Get.find<MainController>().healthData == null){
                  return FatherMotherView(father: null, mother: null);
                }

                return FatherMotherView(mother: me,father: null,);
              }


              return FatherMotherView(mother: data.mother,father: data.father);
            }
          },
        );
      }
}