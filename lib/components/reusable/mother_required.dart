
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/family/family_home.dart';

bool checkMotherStatus(){
// Get.find<MainController>().familyID==null
  if(Get.find<MainController>().familyID==null){

    Get.snackbar("Family Required", "Please add a Mother to access this feature".tr,
    snackPosition: SnackPosition.BOTTOM,
    duration: Duration(seconds: 3),
    backgroundColor: Colors.red.withOpacity(0.8),
    colorText: Colors.white,
    margin: EdgeInsets.all(10),
    borderRadius: 10,
    icon: Icon(Icons.warning, color: Colors.white),
    shouldIconPulse: false,
    animationDuration: Duration(milliseconds: 500),

    dismissDirection: DismissDirection.horizontal,
    forwardAnimationCurve: Curves.easeInOut,
    reverseAnimationCurve: Curves.easeInOut,
    overlayBlur: 0.5,
    overlayColor: Colors.black.withValues(alpha: 0.5),
    barBlur: 0.5,
    mainButton: TextButton.icon(
      onPressed: () {
        Get.to(()=> FamilyHome());
      },
      icon: Icon(Icons.add, color: Colors.white),
      label: Text("Add Mother".tr, style: TextStyle(color: Colors.white)),
    )
    );

    return true;

  }

  if(Get.find<MainController>().healthData==null){
    Get.snackbar("Health Data Required", "Please add your health data to access this feature".tr,
    snackPosition: SnackPosition.BOTTOM,
    duration: Duration(seconds: 3),
    backgroundColor: Colors.red.withOpacity(0.8),
    colorText: Colors.white,
    margin: EdgeInsets.all(10),
    borderRadius: 10,
    icon: Icon(Icons.warning, color: Colors.white),
    shouldIconPulse: false,
    animationDuration: Duration(milliseconds: 500),

    dismissDirection: DismissDirection.horizontal,
    forwardAnimationCurve: Curves.easeInOut,
    reverseAnimationCurve: Curves.easeInOut,
    overlayBlur: 0.5,
    overlayColor: Colors.black.withValues(alpha:0.5),
    barBlur: 0.5,
    mainButton: TextButton(
      onPressed: () {
        Get.toNamed("/healthData");
      },
      child: Text("Add Health Data".tr, style: TextStyle(color: Colors.white)),
    )
    );

    return true;
  }


  return false;
}