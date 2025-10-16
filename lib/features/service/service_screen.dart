import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/components/custom_app_bar.dart';
import 'package:savemom/components/reusable/mother_required.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/controllers/pregnancy_controller.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/Controller/BottomSheetController.dart';
import 'package:savemom/features/health_profile/heath_monitoring.dart';
import 'package:savemom/features/user/baby_monitoring/baby_monitoring.dart';
import 'package:savemom/features/user/pregnancy_monitoring/pregnancy_monitoring.dart';
import 'package:url_launcher/url_launcher.dart';

class ServiceScreen extends StatefulWidget {
  const ServiceScreen({super.key});

  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen> {
  // Utility: Make a phone call
  void makeCall(String num) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: num);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      print('Could not launch phone app');
    }
  }

  PregnancyController pregnancyController = Get.put(PregnancyController());
  BottomSheetController bottomSheetController =
      Get.find<BottomSheetController>();

  Widget selectPage = SizedBox();

  @override
  Widget build(BuildContext context) {
    final Color accentColor = Theme.of(context).colorScheme.secondary;
    final Color black = Colors.black;
    var width = MediaQuery.of(context).size.width;

    return Scaffold(
      endDrawer: Drawer(
        shape: RoundedRectangleBorder(),
        child: selectPage,
      ),
      appBar: width < 600 ? CustomAppBar("Services".tr, context) : null,
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.only(top: 40, left: 20, right: 20),
          width: double.infinity,
          child: Column(
            children: [
              // Header Image
              Image.asset(
                "assets/icons/customer.png",
                scale: 8,
              ),
              const SizedBox(height: 20),

              Text(
                "As a companion in your pregnancy, we help you with the following"
                    .tr,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              GetBuilder<MainController>(builder: (controller) {
                // Check if the user is pregnant

                return Column(
                  children: [
                    ServiceListButton(
                      iconPath: "assets/selfscreening/ultrasound.png",
                      title: "Health Monitoring",
                      onTap: () {
                        if (checkMotherStatus()) {
                          return;
                        }
                        Get.to(() => HealthMonitoring());
                      },
                      iconScale: 6,
                      accentColor: Colors.blue,
                      black: Colors.black,
                      trailing: const Icon(Icons.arrow_forward_ios_rounded),
                    ),
                    const SizedBox(height: 14),
                    ServiceListButton(
                      iconPath: "assets/icons/pregnancy.png",
                      title: "Pregnancy Monitoring",
                      onTap: () {
                        if (checkMotherStatus()) {
                          return;
                        }
                        Get.to(() => PregnancyMonitoring(
                              userId: Userapi.getUserID()!,
                            ));
                      },
                      iconScale: 6,
                      accentColor: Colors.blue,
                      black: Colors.black,
                      // trailing: Obx(() =>
                      //     pregnancyController.activePregnancies.value > 0
                      //       ? CircleAvatar(
                      //         backgroundColor: getPrimaryColor(context),
                      //         radius: 16,
                      //         child: const Icon(
                      //           Icons.hourglass_bottom,
                      //           color: Colors.white,
                      //           size: 20,
                      //         ),
                      //       )
                      //       : CircleAvatar(
                      //         backgroundColor: getPrimaryColor(context),
                      //         radius: 16,
                      //         child: const Icon(
                      //           Icons.add,
                      //           color: Colors.white,
                      //           size: 20,
                      //         ),
                      //       )
                      // ),
                    ),
                    const SizedBox(height: 14),
                    Builder(builder: (context) {
                      return ServiceListButton(
                        iconPath: "assets/General/baby.png",
                        title: "Baby Monitoring",
                        onTap: width < 600
                            ? () {
                                if (checkMotherStatus()) {
                                  return;
                                }
                                Get.to(() => BabyMonitoring(
                                      userId: Userapi.getUserID()!,
                                    ));
                              }
                            : () {
                                if (checkMotherStatus()) {
                                  return;
                                }
                                Scaffold.of(context).openEndDrawer();
                                setState(() {
                                  selectPage = BabyMonitoring(
                                    userId: Userapi.getUserID()!,
                                  );
                                });
                              },
                        iconScale: 6,
                        accentColor: Colors.blue,
                        black: Colors.black,
                        // trailing: Obx(() =>
                        //     pregnancyController.noOfChildren > 0
                        //       ? CircleAvatar(
                        //         backgroundColor: getPrimaryColor(context),
                        //         radius: 16,
                        //         child: Text(
                        //           pregnancyController.noOfChildren.toString(),
                        //           style: const TextStyle(
                        //           color: Colors.white,
                        //           fontWeight: FontWeight.bold,
                        //           ),
                        //         ),
                        //         )
                        //       : CircleAvatar(
                        //         backgroundColor: getPrimaryColor(context),
                        //         radius: 16,
                        //         child: const Icon(
                        //           Icons.add,
                        //           color: Colors.white,
                        //           size: 20,
                        //         ),
                        //         )
                        // ),
                      );
                    }),
                  ],
                );
              }),

              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }
}

// ServiceListButton Widget
class ServiceListButton extends StatelessWidget {
  final String iconPath;
  final String title;
  final VoidCallback onTap;
  final double iconScale;
  final Color accentColor;
  final Color black;
  final String? subtitle;
  final Widget? trailing;

  const ServiceListButton({
    super.key,
    required this.iconPath,
    required this.title,
    required this.onTap,
    required this.iconScale,
    required this.accentColor,
    required this.black,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
        side: BorderSide(color: Colors.grey.withOpacity(0.9)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8.0),
        highlightColor: getPrimaryColor(context).withOpacity(0.1),
        splashColor: getPrimaryColor(context).withOpacity(0.5),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: ListTile(
            leading: Image.asset(
              iconPath,
              scale: iconScale,
            ),
            title: Text(
              title.tr,
              style: const TextStyle(fontSize: 18),
            ),
            subtitle: subtitle != null
                ? Text(subtitle!.tr,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))
                : null,
            trailing: trailing ?? const Icon(Icons.arrow_forward_ios_rounded),
          ),
        ),
      ),
    );
  }
}
