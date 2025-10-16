
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/actions/allobot_new.dart';
import 'package:savemom/features/allobot/allobot.dart';
import 'package:savemom/features/hospital/hospital_list.dart';
import 'package:savemom/features/popups/doctor_list_popup.dart';
import 'package:savemom/features/popups/healthworker_list_popup.dart';
import 'package:savemom/model/entity.dart';
import 'package:savemom/model/recent_user.dart';
import 'package:savemom/utils/chat_utils.dart';

class ConnectWithUsers extends StatelessWidget {
  const ConnectWithUsers({super.key});

  @override
  Widget build(BuildContext context) {

    final accentColor = Theme.of(context).colorScheme.primary;
    final Black = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
            body: SingleChildScrollView(
              child: Container(
                      padding: EdgeInsets.only(top: 40, left: 20, right: 20),
                      width: double.infinity,
                      child: Column(children: [
                        Image.asset(
              "assets/Chat/consultation.png",
              scale: 8,
                        ),
                        SizedBox(
              height: 20,
                        ),
                        Text(
              "Get Connected with doctors".tr,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
                        ),
                        SizedBox(
              height: 40,
                        ),
                        Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    side: BorderSide(color: Colors.grey)),
                child: InkWell(
                  onTap: () {
              
                    final hospital = Get.find<MainController>().entityID.value;
              
                    if(hospital==null) {
                      showTextToast("Please Select a Hospital", false, context);
              
                      Get.to(()=> HospitalList());
              
                      return;
              
                    }
              
                           Loadingbar.use("Fetching Doctor".tr, () async {
              
                            final defDoctor = await Userapi.getDefaultDoctor(hospital);
              
                            if(defDoctor.success){
                      if(defDoctor.item==null){
                      showModalBottomSheet(context: context, builder:(context) {
                      return DoctorListPopup(
                        selectedDoctor: 
                        Entity(id: "", name: "name"), 
                        selectedHospital: 
                        Entity(id: Get.find<MainController>().entityID.value!, name: "name"), 
                        onSelect: 
                        (v){
              
                   
              
                          if(v==null) return;
              
                      Loadingbar.use("Connecting...", () async {
                        navigateToChat(UserModel(name: v.name, phone: "", id: v.id, image: v.image, email: ""),"doctor");
                      });
                    
                  });
                    },);
                    }else{
              
                      final v = Entity.fromJson(defDoctor.item);
              
                      Loadingbar.use("Connecting...", () async {
                        navigateToChat(UserModel(name: v.name, phone: "", id: v.id, image: v.image, email: ""),"doctor");
                      });
              
                      
              
                    }
              
                            }
                            
                          });
              
                       
              
                  },
                    borderRadius: BorderRadius.circular(8.0),
                    highlightColor: accentColor.withOpacity(0.1),
                    splashColor: accentColor.withOpacity(0.8),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 8),
                      child: ListTile(
                        leading: Image.asset(
                          "assets/Chat/doctor.png",
                          scale: 12,
                        ),
                        title: Text(
                          "Connect with Doctor".tr,
                          style: TextStyle(fontSize: 18),
                        ),
                        trailing:
                            Icon(Icons.arrow_forward_ios_rounded, color: Black),
                      ),
                    ))),
                        SizedBox(
              height: 20,
                        ),
                        Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    side: BorderSide(color: Colors.grey)),
                child: InkWell(
              
                  onTap: () {
              
                    final hospital = Get.find<MainController>().entityID.value;
              
                    if(hospital==null) {
                      showTextToast("Please Select a Hospital", false, context);
              
                      Get.to(()=> HospitalList());
              
                      return;
              
                    }
              
                           Loadingbar.use("Fetching HealthWorker".tr, () async {
              
                            final defDoctor = await Userapi.getDefaultHealthworker(hospital);
              
                            if(defDoctor.success){
                      if(defDoctor.item==null){
                      showModalBottomSheet(context: context,isScrollControlled: true, builder:(context) {
                      return HealthworkerListPopup(
                        selectedDoctor: 
                        Entity(id: "", name: "name"), 
                        selectedHospital: 
                        Entity(id: Get.find<MainController>().entityID.value!, name: "name"), 
                        onSelect: 
                        (v){
              
                   
              
                          if(v==null) return;
              
                      Loadingbar.use("Connecting...", () async {
                        navigateToChat(UserModel(name: v.name, phone: "", id: v.id, image: v.image, email: ""),"healthworker");
                      });
                    
                  });
                    },);
                    }else{
              
                      final v = Entity.fromJson(defDoctor.item);
              
                      Loadingbar.use("Connecting...", () async {
                        navigateToChat(UserModel(name: v.name, phone: "", id: v.id, image: v.image, email: ""), "healthworker");
                      });
              
                      
              
                    }
              
                            }
                            
                          });
              
                       
              
                  },
                    borderRadius: BorderRadius.circular(8.0),
                    highlightColor: accentColor.withOpacity(0.1),
                    splashColor: accentColor.withOpacity(0.8),
                     
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 8),
                      child: ListTile(
                        leading: Image.asset(
                          "assets/Chat/nurse.png",
                          scale: 12,
                        ),
                        title: Text(
                          "Connect with Health worker".tr,
                          style: TextStyle(fontSize: 18),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Black,
                        ),
                      ),
                    ))),
              
                              SizedBox(
              height: 20,
                        ),
                        Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    side: BorderSide(color: Colors.grey)),
                child: InkWell(
                    borderRadius: BorderRadius.circular(8.0),
                    highlightColor: accentColor.withOpacity(0.1),
                    splashColor: accentColor.withOpacity(0.8),
              
                    onTap: () {
                      Get.to(()=> AllobotNew(),
                      transition: Transition.rightToLeft
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 8),
                      child: ListTile(
                        leading: Image.asset(
                          "assets/Chat/chatbot.png",
                          scale: 12,
                        ),
                        title: Text(
                          "Connect with Allobot".tr,
                          style: TextStyle(fontSize: 18),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.black,
                        ),
                      ),
                    ))),
                      ]),
                    ),
            ),
    
    );
  }
}