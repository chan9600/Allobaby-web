

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/requests/user/pregnancy_api.dart';
import 'package:savemom/features/user/pregnancy_dashboard/pregnancy_dashboard.dart';

import 'package:savemom/model/health_data.dart';

class PregnancyController extends GetxController {


  int totalDays = 1;
  int daysPassed = 0;
  int daysRemaining = 0;
  double progress = 0.0;

  RxString status = "".obs;


  void calculate(HealthData healthData) {
    final now = DateTime.now();

    status = healthData.pregnancyStatus!.obs;

    switch (healthData.pregnancyStatus) {
      case "notpregnant":
        totalDays = healthData.averageCycle?.toInt() ?? 28;
        int sinceLMP = now.difference(healthData.lmpDate!).inDays;
        daysPassed = sinceLMP % totalDays;
        progress = daysPassed / totalDays;
        break;

      case "pregnant":
        totalDays = 280;
        final edd = healthData.lmpDate!.add(Duration(days: 280));
        daysPassed = now.difference(healthData.lmpDate!).inDays;
        daysRemaining = edd.difference(now).inDays;
        progress = daysPassed / totalDays;
        break;

      case "withbaby":
        totalDays = 1000;
        daysPassed = now.difference(healthData.lastDeliveryDate!).inDays;
        progress = daysPassed / totalDays;
        break;

      default:
        progress = 0.0;
    }

    progress = progress.clamp(0.0, 1.0);
    update();

    print("PregnancyController: ${status.value}, Days Passed: $daysPassed, Days Remaining: $daysRemaining, Progress: $progress");

  }


 

  var activePregnancies = 0.obs;
  var noOfPregnancies = 0.obs;
  var noOfChildren = 0.obs;
  var nextImmunizationDateBaby = Rxn<DateTime?>(null);
  var nextImmunizationDateMother = Rxn<DateTime?>(null);



  void fetchPregnancySummary() async {


    final req = await newGetRequest("/pregnancy/summary");

    print(req.item);

    // final dynamic data = {
    //         "activePregnancies": 0,
    //         "noOfPregnancies": 0,
    //         "noOfChildren": 0,
    //         "nextImmunizationDateBaby": null,
    //         "nextImmunizationDateMother": nextImmunizationDateMother.value
    //     };

    final data = req.item;


    activePregnancies.value = data["activePregnancies"] ?? 0;
    noOfPregnancies.value = data["noOfPregnancies"] ?? 0;
    noOfChildren.value = data["noOfChildren"] ?? 0;
    nextImmunizationDateBaby.value = data["nextImmunizationDateBaby"] != null
        ? DateTime.parse(data["nextImmunizationDateBaby"])
        : null;
    nextImmunizationDateMother.value = data["nextImmunizationDateMother"] != null
        ? DateTime.parse(data["nextImmunizationDateMother"])
        : null;


    update();

  }


  RxBool isPregnancyLoading = false.obs;

  RxBool isPregnant = false.obs;

  RxString gestationalAge = "".obs;
  RxString estimatedDueDate = "".obs;
  RxString trimester = "".obs;

  Rx<PregnancyInfo?> latestPregnancy = Rx<PregnancyInfo?>(null);

  Future<void> getLatestPregnancy() async {

    final req = await PregnancyApi.getLatestPregnancy(Userapi.getUserID()!);

    if(req.success){
    if(req.item!=null){

    latestPregnancy.value = PregnancyInfo.fromJson(req.item);

    // Format gestational age as '16w 2d'
    int totalDays = DateTime.now().difference(latestPregnancy.value!.lmpDate).inDays;
    int weeks = totalDays ~/ 7;
    int days = totalDays % 7;
    gestationalAge.value = days > 0 ? "${weeks}w ${days}d" : "${weeks}w";

    estimatedDueDate.value = DateFormat("MMM d yyyy").format(latestPregnancy.value!.estimatedDueDate);
    trimester.value = latestPregnancy.value!.trimesters.toString();

    if(latestPregnancy.value!.status?.toLowerCase() == "active"){
      isPregnant.value = true;
    }

  }else{
    latestPregnancy.value = null;
    gestationalAge.value = "";
    estimatedDueDate.value = "";
    trimester.value = "";
    isPregnant.value = false;
  }

    }else{
      latestPregnancy.value = null;
      gestationalAge.value = "";
      estimatedDueDate.value = "";
      trimester.value = "";
      isPregnant.value = false;
    }

  }


  @override
  void onInit() {
    super.onInit();
    // fetchPregnancySummary();
    getLatestPregnancy();
  }

  }

  

