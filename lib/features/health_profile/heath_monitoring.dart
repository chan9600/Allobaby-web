import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/controllers/allowear_controller.dart';
import 'package:savemom/controllers/family_controller.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/allowear/device_search_page.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/Controller/BottomSheetController.dart';
import 'package:savemom/features/graph/allowear.dart';
import 'package:savemom/features/health_profile/daily_activity_info.dart';
import 'package:savemom/features/health_profile/daily_vital_editor.dart';

import 'package:savemom/features/health_profile/graphs/daily_data_graphs.dart';
import 'package:savemom/features/health_profile/graphs/vital_graphs.dart';
import 'package:savemom/features/health_profile/parent_view.dart';

import 'package:savemom/features/health_profile/to_do.dart';
import 'package:savemom/features/health_profile/health_slide_cards.dart';

class HealthMonitoring extends StatefulWidget {
  const HealthMonitoring({super.key});

  @override
  State<HealthMonitoring> createState() => _HealthMonitoringState();
}

class _HealthMonitoringState extends State<HealthMonitoring> {
  Future<void> _refreshData() async {
    Get.back();
    Get.to(() => HealthMonitoring());
  }

  DateTime selectedDate = DateTime.now();
  final ScrollController _scrollController = ScrollController();
  bool _isFabVisible = true;

  final bottomSheetController = Get.find<BottomSheetController>();

  AllowearController allowearController = Get.put(AllowearController());
  FamilyController familyController = Get.put(FamilyController());

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    final mainController = Get.put(MainController());
    return Scaffold(
      key: mainController.scaffoldKey,
      endDrawer: Obx(() {
        // show the content if present, else show an empty sized box
        final content = mainController.endDrawerContent.value;
        return content != null
            ? Drawer(
                shape: RoundedRectangleBorder(),
                child: SafeArea(child: content),
              )
            : SizedBox.shrink();
      }),
      floatingActionButton: _isFabVisible
          ? GetBuilder<AllowearController>(
              init: allowearController,
              builder: (controller) {
                if (controller.isConnected) {
                  return FloatingActionButton.extended(
                    onPressed: () {
                      // Add your allowear device action here
                    },
                    label: Text("Wearable Device".tr),
                    backgroundColor: getPrimaryColor(context),
                    icon: Image.asset(
                      "assets/allowear/bracelet_white.png",
                      width: 30,
                      height: 30,
                      fit: BoxFit.cover,
                    ),
                  );
                } else {
                  return FloatingActionButton.extended(
                    onPressed: () {
                      Get.to(() => DeviceSearchPage());
                    },
                    label: Text("Connect Device".tr),
                    backgroundColor: getPrimaryColor(context),
                    icon: const Icon(Icons.bluetooth),
                  );
                }
              },
            )
          : null,
          
      appBar: AppBar(
        title: Text("Health Monitoring".tr),
        
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Daily Vital',
            onPressed: width < 600
                ? () {
                    // Navigate to Daily Vital Editor page
                    Get.to(() => DailyVitalEditor());
                  }
                : () {
                    final mainController = Get.find<MainController>();
                    final fullView = DailyVitalEditor();
                    mainController.openEndDrawerWith(fullView);
                  },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              spacing: 16,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // if(Get.find<MainController>().healthData?.pregnancyStatus=="pregnant")
                //   ...[
                //     buildBabyInfo(context),
                //     buildActionOptions(),
                //   ]
                // else

                ParentView(),
                Divider(
                  color: Colors.grey.shade200,
                ),
                HealthSlider(),
                ToDoPregnancy(),
                // Divider(color: Colors.grey.shade100,),
                DailyDataGraphs(user_id: Userapi.getUserID()!),
                VitalGraphs(user_id: Userapi.getUserID()!),
                SizedBox(
                  height: 110,
                )
                // DailyActivityInfo(selectedDate: selectedDate),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildBabyInfo(BuildContext context) {
    return Center(
      child: Column(
        children: [
          SizedBox(
              width: 180,
              child: Image.asset(
                "assets/bottomsheet/water/baby.png",
              )),
          Text(
            Get.find<MainController>().healthData?.lmpDate != null
                ? getPregnancyDuration(
                        Get.find<MainController>().healthData?.lmpDate)
                    .tr
                : "No LMP Date".tr,
            style: TextStyle(
                fontSize: 20,
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget buildActionOptions() {
    return Container(
        padding: EdgeInsets.all(15),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade300)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              spacing: 5,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.keyboard_double_arrow_right_sharp,
                  color: getPrimaryColor(context),
                  size: 28,
                ),
                Text(
                  (DateTime.now()
                              .difference(Get.find<MainController>()
                                      .healthData
                                      ?.lmpDate ??
                                  DateTime.now())
                              .inDays +
                          1)
                      .toString(),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                Text(
                  "Pday".tr,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey),
                )
              ],
            ),
            Column(
              spacing: 5,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.keyboard_double_arrow_right_sharp,
                  color: getPrimaryColor(context),
                  size: 28,
                ),
                Text(
                  Get.find<MainController>()
                          .healthData
                          ?.riskStatus
                          ?.capitalize ??
                      "Low".tr,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                Text(
                  "Risk Status".tr,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey),
                )
              ],
            ),
            Column(
              spacing: 5,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.keyboard_double_arrow_right_sharp,
                  color: getPrimaryColor(context),
                  size: 28,
                ),
                Obx(() => Text(
                      bottomSheetController.latestActivity.value?.date != null
                          ? DateFormat("dd-MM-yyyy").format(
                              bottomSheetController.latestActivity.value!.date!)
                          : "---",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    )),
                Text(
                  "Last Screened".tr,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey),
                )
              ],
            )
          ],
        ));
  }
}

String getPregnancyDuration(DateTime? lmpDate) {
  if (lmpDate == null) return "No LMP Date";
  final now = DateTime.now();
  final difference = now.difference(lmpDate);
  final weeks = difference.inDays ~/ 7;
  final days = difference.inDays % 7;
  return "$weeks weeks${days > 0 ? ' $days days' : ''}";
}
