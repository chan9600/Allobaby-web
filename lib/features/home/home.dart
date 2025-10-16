import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/spacings.dart';
import 'package:savemom/Config/text_style.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/components/custom_app_bar.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/config_controller.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/controllers/pregnancy_controller.dart';
import 'package:savemom/features/allobot/report_button.dart';
import 'package:savemom/features/family/family_home.dart';
import 'package:savemom/features/health_profile/heath_monitoring.dart';
import 'package:savemom/features/home/health_info_right.dart';
import 'package:savemom/features/home/home_slider.dart';
import 'package:savemom/features/home/important_actions.dart';
import 'package:savemom/features/home/pregnancy_countdown.dart';
import 'package:savemom/features/home/update_lmp.dart';
import 'package:savemom/features/home/update_lmp_date_tile.dart';
import 'package:savemom/features/mensuration_tracker/mensuration_tracker.dart';
import 'package:savemom/features/newsfeed/content_list.dart';
import 'package:savemom/features/service/service_screen.dart';
import 'package:savemom/features/user/baby_monitoring/baby_monitoring.dart';
import 'package:savemom/features/user/pregnancy_monitoring/pregnancy_monitoring.dart';
import 'package:savemom/features/user/pregnancy_record/complete_pregnancy_dialog.dart';
import 'package:savemom/utils/checker.dart';
import 'package:skeletonizer/skeletonizer.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final ConfigController controller = Get.put(ConfigController());

  @override
  Widget build(BuildContext context) {
    final mainController = Get.put(MainController());
    var width = MediaQuery.of(context).size.width;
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
      appBar: width < 600
          ? PreferredSize(
              preferredSize:
                  Size(double.infinity, AppBar().preferredSize.height),
              child: Obx(
                  () => CustomAppBar(controller.homePageTitle.value, context)))
          : null,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GetBuilder<MainController>(
                  builder: (controller) => Text(
                      "${"Welcome".tr} ${controller.name.text}".tr,
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                          overflow: TextOverflow.ellipsis))),
              Container(
                child: Row(
                  children: [
                    Expanded(flex: 4, child: PregnancyCountdown()
                        // IntroCardLeft(),
                        ),
                    // Expanded(child:IntroCardRight())
                    Expanded(flex: 3, child: HealthInfoRight())
                  ],
                ),
              ),

              mediumSpacingBox(),
              HomeSlider(),
              mediumSpacingBox(),
              mainController.isHealthDataLoaded &&
                      (mainController.familyID == null ||
                          mainController.healthData == null)
                  ? ServiceListButton(
                      iconPath:
                          "assets/General/family.png", // Use a relevant icon from assets
                      title: "Manage Family".tr,
                      subtitle: "Add Mother to start monitoring her health".tr,

                      onTap: () {
                        Get.to(() => FamilyHome(),
                            transition: Transition.rightToLeft);
                      },
                      iconScale: 6,
                      accentColor: Colors.red,
                      black: Colors.black,
                    )
                  : Container(),
              GetBuilder<MainController>(
                builder: (controller) => controller.healthData == null
                    ? Container()
                    : Skeletonizer(
                        enabled: controller.healthData == null,
                        child: buildPregnancyStatusCard(context, controller,width)),
              ),
              //  mediumSpacingBox(),
              GetBuilder<MainController>(builder: (controller) {
                final lmpDate = controller.healthData?.lmpDate;
                final averageCycle =
                    controller.healthData?.averageCycle?.toInt() ?? 28;
                final nextCycleDate = lmpDate != null
                    ? lmpDate.add(Duration(days: averageCycle))
                    : null;
                final isMine =
                    controller.healthData?.userId == Userapi.getUserID();
                final isPregnant =
                    controller.healthData?.pregnancyStatus == "pregnant";
                return isMine &&
                        !isPregnant &&
                        nextCycleDate != null &&
                        nextCycleDate.isBefore(DateTime.now())
                    ? UpdateLmpDateTile()
                    : SizedBox.shrink();
              }),
              GetBuilder<MainController>(
                builder: (controller) {
                  if (controller.gender.toLowerCase() == "female") {
                    return Column(
                      children: [
                        mediumSpacingBox(),
                        controller.homePageAISummary == null
                            ? Skeletonizer(
                                enabled: true,
                                child: buildSummaryCard("Loading...", context),
                              )
                            : buildSummaryCard(
                                controller.homePageAISummary!, context),
                        mediumSpacingBox(),
                      ],
                    );
                  } else {
                    return SizedBox.shrink();
                  }
                },
              ),

              ImportantActions(),

              mediumSpacingBox(),

              Text("Newsfeed".tr, style: headingStyle(context)),

              mediumSpacingBox(),

              ContentList(),
              SizedBox(
                height: 10,
              )
            ],
          ),
        ),
      ),

      // bottomNavigationBar: ElevatedButton(
      //   style: ElevatedButton.styleFrom(
      //       minimumSize: Size(MediaQuery.of(context).size.width, 92),

      //       backgroundColor: Colors.black,
      //       shape: RoundedRectangleBorder(
      //           borderRadius: BorderRadius.vertical(top: Radius.circular(20)))),
      //   onPressed: () async {
      //    await  Get.to(()=>AddUser(),transition: Transition.rightToLeft);
      //     setState(() {
      //     });
      //   },
      //   child: Row(
      //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //     children: [
      //       Text(
      //         "Add Users".tr,
      //         style:const TextStyle(fontSize: 20,color: Colors.white),
      //       ),
      //       const Icon(
      //         Icons.add_circle_outline,
      //         size: 30,
      //         color: Colors.white,
      //       )
      //     ],
      //   ),
      // )
    );
  }
}

Widget buildPregnancyStatusCard(
    BuildContext context, MainController controller,double width) {
  Widget? page;
  String heading = controller.healthData?.pregnancyStatus == "pregnant"
      ? "Pregnancy Status".tr
      : "Current Status".tr;

  if (controller.healthData?.pregnancyStatus == "notpregnant") {
    page = HealthMonitoring();
  } else if (controller.healthData?.pregnancyStatus == "pregnant") {
    page = PregnancyMonitoring(userId: Userapi.getUserID()!);
  } else {
    page = BabyMonitoring(userId: Userapi.getUserID()!);
  }

  int weeksPregnant = (controller.daysPassedPregnancy.value / 7).toInt();
  DateTime dueDate = controller.healthData?.edDate ?? DateTime.now();
  final averageCycle = (controller.healthData?.averageCycle)?.toInt() ?? 28;
  String formattedDueDate = DateFormat("dd-MM-yyyy").format(dueDate);
  String gender = controller.gender.toLowerCase();
  String text = gender == "male"
      ? "Mother is $weeksPregnant weeks pregnant.\n"
          "Her estimated due date is $formattedDueDate."
      : "You are $weeksPregnant weeks pregnant.\n"
          "Your estimated due date is $formattedDueDate.";

  pregnacyCheckAction(
      controller.healthData?.pregnancyStatus ?? "",
      () {
        final nextPeriodDate =
            controller.healthData?.lmpDate?.add(Duration(days: averageCycle)) ??
                DateTime.now();

        formattedDueDate = DateFormat("dd-MM-yyyy").format(nextPeriodDate);

        if (gender == "female") {
          text = "Your next cycle date - $formattedDueDate.\n"
              "You are currently in a $averageCycle days period cycle.";
        } else {
          text = "Mother's next cycle date - $formattedDueDate.\n"
              "She is currently in a $averageCycle days period cycle.";
        }
      },
      () {},
      () {
        text =
            "Your baby is born on ${DateFormat("dd-MM-yyyy").format(controller.healthData?.lastDeliveryDate ?? DateTime.now())}.\n"
            "${Get.find<PregnancyController>().nextImmunizationDateBaby.value != null ? "Next immunization date is ${DateFormat("dd-MM-yyyy").format(Get.find<PregnancyController>().nextImmunizationDateBaby.value!)}." : "No immunization date available."}";
      });

  return GestureDetector(
      onTap:width<600? () async {
        // Handle LMP Update for "notpregnant" status
        if (controller.healthData?.pregnancyStatus == "notpregnant") {
          // NEW LOGIC: Navigate to Menstruation Tracker with real data
          Get.to(
              () => MensurationTracker(
                    initialLmpDate: controller.healthData?.lmpDate,
                    initialCycleLength:
                        controller.healthData?.averageCycle?.toInt(),
                  ),
              transition: Transition.rightToLeft);

          // OLD LOGIC: Show LMP Dialog (commented out - can be reverted if needed)
          /*
          final result = await triggerUpdateLMPDialog(
            context, 
            currentLMPDate: controller.healthData?.lmpDate
          );
          
          if (result != null && result.success) {
            // Refresh the data after successful update
            await controller.loadProfileData();
          }
          */
        } else if (page != null) {
          // Navigate to respective monitoring page for other statuses
          Get.to(page);
        }
      }:(){
        if (controller.healthData?.pregnancyStatus == "notpregnant") {
          final mainController = Get.find<MainController>();
      final fullView = MensurationTracker(
                    initialLmpDate: controller.healthData?.lmpDate,
                    initialCycleLength:
                        controller.healthData?.averageCycle?.toInt(),
                  );
      mainController.openEndDrawerWith(fullView);
        }
        else if (page != null) {
          // Navigate to respective monitoring page for other statuses
          Get.to(page);
        }
      },
      child: buildStatusCard(heading, text, context, controller));
}

Widget buildSummaryCard(String summary, BuildContext context) {
  return Card(
    elevation: 4,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.summarize, color: getPrimaryColor(context)),
                  const SizedBox(width: 8),
                  Text(
                    'Summary'.tr,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: getPrimaryColor(context),
                    ),
                  ),
                ],
              ),
              ReportIconButton(response: summary)
            ],
          ),
          const SizedBox(height: 12),
          Text(
            summary.tr,
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    ),
  );
}

Widget buildStatusCard(String heading, String text, BuildContext context,
    MainController controller) {
  return Container(
    // margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Card(
      // elevation: 8,
      shadowColor: getPrimaryColor(context).withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              getPrimaryColor(context),
              getPrimaryColor(context).withOpacity(0.8),
            ],
            stops: const [0.0, 1.0],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: getPrimaryColor(context).withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Background pattern/decoration
              Positioned(
                right: -20,
                top: -20,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
              Positioned(
                right: -40,
                bottom: -30,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
              // Main content
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header section
                    Row(
                      children: [
                        // Container(
                        //   padding: const EdgeInsets.all(12),
                        //   decoration: BoxDecoration(
                        //     color: Colors.white.withOpacity(0.2),
                        //     borderRadius: BorderRadius.circular(12),
                        //   ),
                        //   child: const Icon(
                        //     Icons.pregnant_woman,
                        //     size: 28,
                        //     color: Colors.white,
                        //   ),
                        // ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      heading.tr,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Icon(
                                      Icons.arrow_forward_ios,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                text.tr,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white.withOpacity(0.9),
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Button section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: _buildActionButton(
                            context: context,
                            controller: controller,
                            icon: controller.healthData?.pregnancyStatus ==
                                    "pregnant"
                                ? Icons.update_outlined
                                : Icons.update_outlined,
                            label: "Update Status".tr,
                            onPressed: () async {
                              if (controller.healthData?.pregnancyStatus !=
                                  "pregnant") {
                                final result = await triggerUpdateLMPDialog(
                                  context,
                                  currentLMPDate:
                                      controller.healthData?.lmpDate,
                                );

                                if (result != null && result.success) {
                                  await controller.loadProfileData();
                                }
                              } else {
                                if (Get.find<PregnancyController>()
                                        .latestPregnancy
                                        .value !=
                                    null) {
                                  // final req = await triggerPregnancyCompleteDialog(
                                  //   Get.find<PregnancyController>().latestPregnancy.value!.lmpDate,
                                  //   context,
                                  // );

                                  // if (req == null) return;

                                  // if (req.success == true) {
                                  //   showTextToast(req.detail, req.success, context);
                                  //   Get.back();
                                  //   await Get.find<MainController>().loadProfileData();
                                  //   await Get.find<PregnancyController>().getLatestPregnancy();
                                  // } else {
                                  //   showTextToast(req.detail, req.success, context);
                                  // }

                                  Get.to(() => PregnancyMonitoring(
                                        userId: Userapi.getUserID()!,
                                      ));
                                }
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _buildActionButton({
  required BuildContext context,
  required MainController controller,
  required IconData icon,
  required String label,
  required VoidCallback onPressed,
}) {
  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: ElevatedButton.icon(
      icon: Icon(
        icon,
        color: getPrimaryColor(context),
        size: 20,
      ),
      label: Text(
        label,
        style: TextStyle(
          color: getPrimaryColor(context),
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: getPrimaryColor(context),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: Colors.white.withValues(alpha: .3),
            width: 1,
          ),
        ),
      ),
      onPressed: onPressed,
    ),
  );
}
