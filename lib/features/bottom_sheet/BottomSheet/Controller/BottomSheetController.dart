import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/dailyApi.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/widgets/Exercise.dart';
import 'package:savemom/model/daily_activity.dart';

class BottomSheetController extends GetxController {

  Rx<DailyActivity?> latestActivity = Rx<DailyActivity?>(null);

  @override
  void onInit() {
    super.onInit();

   getLatest();

  }

  void getLatest() async {
    final response = await Dailyapi.getLastActivity();

    print(response.item);
   latestActivity.value =  DailyActivity.fromJson(response.item);

  if(latestActivity.value!=null && latestActivity.value!.date!.toIso8601String().substring(0,10) == DateTime.now().toIso8601String().substring(0,10)) {
     
     print(latestActivity.value?.exercises);
     
     bottomSheetData = {
      
      "feeling": latestActivity.value?.feeling ?? "",
      "exercises":  [],
      "glassOfWater": latestActivity.value?.glassOfWater ?? 0,
      "tabletsTaken": latestActivity.value?.medicine ?? [],
      "bedTime": latestActivity.value?.bedTime ?? "",
      "wakeUpTime": latestActivity.value?.wakeupTime ?? "",
      "sleepDuration": latestActivity.value?.sleepDuration ?? 0,
      "symptoms": latestActivity.value?.symptoms ?? []
    };
    } 


    update();
  }

  TextEditingController bedtime = TextEditingController();
TextEditingController waketime = TextEditingController();

 TimeOfDay? selectedBedTime;
 TimeOfDay? selectedWakeTime;

      Map<String,dynamic> bottomSheetData = {
    "feeling":"",
    "exercises":[],
    "glassOfWater":0,
    "tabletsTaken":[],
    "bedTime": "",
    "wakeUpTime":"",
    "sleepDuration":0,
    "symptoms":[]
  };
  void setBottomSheetData(key,value) async{
    if(bottomSheetData.containsKey(key)){
      bottomSheetData[key] = value;

      
      update();
    }
  }



    void setbottomSheetDataArray(key,val) async {



    List<dynamic> ls = bottomSheetData[key];

    if(val==0){
      
      ls = [];
      
      bottomSheetData[key] = ls;

      update();
      return;
    }

    if(val=="Normal") {
      ls = ["Normal"];
      bottomSheetData[key] = ls;
      update();
      return;
    }else if(key=="symptoms") {
      if(ls.contains("Normal")) {
        ls.remove("Normal");
      }
    }


    


    if(!ls.contains(val)) {
      ls.add(val);
    } else {
      ls.remove(val);
    }

    bottomSheetData[key] = ls;



    // await insertOrUpdateDaily(json.encode(bottomSheetData), "daily");

    update();
  }


    int currpage = 0;
  void pageChanged(int i){

          currpage=i;
          update();

  }


    Future<void> updateDailyScreening() async {

      final exercises = bottomSheetData["exercises"].map((e) => exerciseList[e]).toList();

      var data = {...bottomSheetData, "exercises": exercises};

      if (selectedBedTime != null) {
        final bedTime24 = "${selectedBedTime!.hour.toString().padLeft(2, '0')}:${selectedBedTime!.minute.toString().padLeft(2, '0')}";
        print(bedTime24);
        data["bedTime"] = bedTime24;

      } 

      if (selectedWakeTime != null) {
        final wakeTime24 = "${selectedWakeTime!.hour.toString().padLeft(2, '0')}:${selectedWakeTime!.minute.toString().padLeft(2, '0')}";
        print(wakeTime24);
        data["wakeUpTime"] = wakeTime24;
      } 

      data["activity_date"] = DateTime.now().toIso8601String();

     final response = await Dailyapi.addScreeningData(data);
      Get.back();
      showToast(response.detail, response.success);

  }
  
  
}