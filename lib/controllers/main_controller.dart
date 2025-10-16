

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:localstorage/localstorage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'package:savemom/controllers/pregnancy_controller.dart';
import 'package:savemom/features/family/alert_join_family.dart';
import 'package:savemom/features/signin/Signin.dart';
import 'package:savemom/model/health_data.dart';
import 'package:savemom/model/recent_user.dart';
import 'package:savemom/services/ai.dart';
import 'package:savemom/services/firebase.dart';
import 'package:savemom/services/notification_service.dart';

class MainController extends GetxController {

  String? familyID;

    final name = TextEditingController();
  final adline1 = TextEditingController();
  final adline2 = TextEditingController();
  String? image;
  final phone = TextEditingController();
  final email = TextEditingController();
  final city = TextEditingController();
  final pincode = TextEditingController();

  final userId = TextEditingController();

  String gender = "";

  HealthData? healthData;
  bool isHealthDataLoaded = false;

  



  RxInt daysPassedPregnancy = 0.obs;

  DateTime? lastScreened;

  void setLastScreened(DateTime date) {
    lastScreened = date;
    update();
  }

  String? homePageAISummary;

  bool summaryLoading = false;

  void fetchHomePageAISummary() async {
    summaryLoading = true;
    update();


    if(healthData?.pregnancyStatus == null){

      String intro = "Welcome to Allobaby , ";
      
      if(gender=="male"){
        homePageAISummary = intro +  "Please join a family to use all features of Allobaby";
      }else{
        homePageAISummary =  intro + "Please register your pregnancy in Services to monitor your pregnancy";
      }
      summaryLoading = false;
      update();
      return;
    }


    String date = DateFormat("dd-MM-yyyy").format(DateTime.now());

    // if (localStorage.getItem("summary-$date") != null) {
    //   homePageAISummary = localStorage.getItem("summary-$date");

    //   return;
    // }


  //  final summary = await Ai.generateHomePageSummary(
  //                 healthData?.pregnancyStatus ?? "skip",
  //                 healthData?.lmpDate?.toIso8601String() ?? "",
  //                 healthData?.edDate?.toIso8601String() ?? "",
  //                 healthData?.lastDeliveryDate?.toIso8601String() ?? "",
  //                 healthData?.averageCycle.toString() ?? "30",
  //                daysPassedPregnancy.value,
  //                 Get.find<MainController>()
                
  //               );

    final req= await Userapi.getDailySummary();

    final summary = req.success  ? req.detail : "Welcome to Allobaby";


    homePageAISummary = summary;

    localStorage.setItem("summary-$date", summary);
    summaryLoading = false;

    update();
  }

  



  void loadDataInGloabalUser(){
    Get.find<GlobalUserController>().id = localStorage.getItem("id") ?? "";

    Get.find<GlobalUserController>().name = name.text;
    Get.find<GlobalUserController>().phone = phone.text;
    Get.find<GlobalUserController>().user = UserModel(name: name.text, phone: phone.text,
     id: localStorage.getItem("id") ?? "",
      image: image, email: email.text);

  }

    Rx<String?> entityID = Rx<String?>(null);


    Future<void> loadProfileData() async {
      await  newGetRequest("/verify");
    final response = await Userapi.getMe();
    if (response.success && response.item != null) {
      final data = response.item as Map<String, dynamic>;
      name.text = data['name'] ?? '';
      adline1.text = data['adline1'] ?? '';
      adline2.text = data['adline2'] ?? '';
      image = data['image'];
      phone.text = data['phone'] ?? '';
      email.text = data['email'] ?? '';
      city.text = data['city'] ?? '';
      pincode.text = data['pincode'] ?? '';

      familyID = data['familyID'];

      userId.text = data['user_name'] ?? '';

      if(familyID == null || familyID!.isEmpty) {
        showJoinFamilyAlert();
      }

      gender = data["gender"] ?? "";

      entityID.value = data["entity"];


      loadDataInGloabalUser();

      if(response.item["healthData"] != null){
         healthData = HealthData.fromJson(response.item["healthData"]);
         Get.find<PregnancyController>().calculate(healthData!);
        daysPassedPregnancy.value = DateTime.now().difference(healthData?.lmpDate ?? DateTime.now()).inDays;


      }
        fetchHomePageAISummary();

    } else {

    }
    isHealthDataLoaded = true;
    update();
  }




  Timer? timer;

  RxBool notification = false.obs;


      void checkNotificationPermission() async{
      final status = await Permission.notification.isGranted;
      notification = status.obs;
     update();

    }


        Future<bool> toggleNotificationPermission(bool val) async {

        if(val){
        await OurFirebase.deleteMessagingToken();
        notification = false.obs;
        localStorage.setItem("notification","0");
        update();
        return false;
        }else{
        localStorage.setItem("notification","1");
         final stat = await NotificationService.requestNotificationPermissions();
         if(!stat){
        localStorage.setItem("notification","0");

         }
         notification = stat.obs;
         update();
         return stat;

        }
    }

    @override
    void onInit(){
      super.onInit();



      

      loadProfileData();


            try {

                  NotificationService.requestNotificationPermissions().then((v){
    notification = v.obs;
    update();
  });
        
      } catch (e) {
        
      }

      // Timer(Duration(seconds:3),showJoinFamilyAlert);


    }

    showJoinFamilyAlert() {
        Get.dialog(FamilyJoinDialog());

    }

 
  final scaffoldKey = GlobalKey<ScaffoldState>();


  final Rxn<Widget> endDrawerContent = Rxn<Widget>();

  
  void openEndDrawerWith(Widget content) {
    endDrawerContent.value = content;
    // Ensure UI updates before calling open — use microtask
    Future.microtask(() {
      scaffoldKey.currentState?.openEndDrawer();
    });
  }

  /// close drawer and clear content (optional)
  void closeEndDrawer({bool clearContent = true}) {
    scaffoldKey.currentState?.closeEndDrawer();
    if (clearContent) endDrawerContent.value = null;
  }


}


