import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/features/signin/controller/signup_controller.dart';
import 'package:savemom/features/signin/signup/Initial/AddressDetails.dart';
import 'package:savemom/features/signin/signup/Initial/InitialDetails.dart';
import 'package:savemom/features/signin/signup/Initial/LastCycleUI.dart';
import 'package:savemom/features/signin/signup/Initial/ParentsDetails.dart';

class Pregnancystatus extends StatelessWidget {
  Pregnancystatus({super.key});

  final List<String> keys = [
  "notpregnant",
  "pregnant",
  "withbaby"
  ];
  final List<String> listvalues = [
    "Not Pregnant",
    "Pregnant",
    "Having Baby"
  ];

  final Signupcontroller sc = Get.put(Signupcontroller());

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    final primaryColor = Get.theme.primaryColor;
    final white = Colors.white;
    final black = Colors.black;
    final accentColor = Get.theme.colorScheme.secondary;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Container(
              
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32),
              width:width<600? double.infinity:600,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 32),
                  Text(
                    sc.gender == "Female"
                        ? "Pregnancy Status".tr
                        : "Partner Pregnancy Status".tr,
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    "Please select your current pregnancy status".tr,
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 40),
                  GetBuilder<Signupcontroller>(
                    init: Signupcontroller(),
                    builder: (controller) => ListView.builder(
                      itemCount: listvalues.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) => Column(
                        children: [
                          Container(
                       
                    
                            decoration: BoxDecoration(
                                   color: controller.pregnancyStatus == keys[index]
                                ? primaryColor.withValues(
                                    alpha: 0.08,
                                  )
                                : white,
                              border: Border.all(
                                color: controller.pregnancyStatus == keys[index]
                                    ? primaryColor
                                    : Colors.grey.withValues(
                                        alpha: 0.8,),
                              ),
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                    
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8.0),
                              highlightColor: accentColor.withOpacity(0.1),
                              splashColor: accentColor.withOpacity(0.8),
                              onTap: () {
                                controller.pregnancyStatus = keys[index];
                                controller.update();
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(top: 8, bottom: 8),
                                child: ListTile(
                                  leading: Image.asset(
                                    index == 0
                                      ? 'assets/General/parents.png'
                                      : index == 1
                                        ? 'assets/General/pregnant.png'
                                        : 'assets/General/baby.png',
                                    width: 32,
                                    height: 32,
                                  ),
                                  title: Text(
                                    listvalues[index].tr,
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: controller.pregnancyStatus == keys[index]
                                          ? primaryColor
                                          : black,
                                      fontWeight:
                                          controller.pregnancyStatus == keys[index]
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                    ),
                                  ),
                                  trailing: Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    color: black,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                  Row(spacing: 10,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Expanded(
                      //   child: OutlinedButton.icon(
                      //     onPressed: () {
                      //       sc.pregnancyStatus = "notpregnant";
                      //       sc.update();
                      //       Get.to(() => InitialDetails(),
                      //           transition: Transition.rightToLeft);
                      //     },
              
                      //     label: Text(("Skip".tr).toUpperCase()),
                      //     style: OutlinedButton.styleFrom(
                      //       side: BorderSide(color: primaryColor),
                      //       minimumSize: const Size(100, 48),
                      //       shape: RoundedRectangleBorder(
                      //         borderRadius: BorderRadius.circular(32),
                      //       ),
                      //       elevation: 2,
                      //       backgroundColor: white,
                      //     ),
                      //   ),
                      // ),
                      const Spacer(),
                      GetBuilder<Signupcontroller>(
                        init: Signupcontroller(),
                        builder: (controller) => ElevatedButton.icon(
                          onPressed: () {
                            if (controller.pregnancyStatus == "" || 
                                controller.pregnancyStatus == "skip") {
                                showTextToast("Please select Pregnancy Status", false, context);
                      
                            } else {
                              // Get.to(() => ParentDetails(),
                              //     transition: Transition.rightToLeft);
                      
                              Get.to(()=> LastCycleUI());
                            }
                          },
                              
                          label: Text(("Continue".tr).toUpperCase()),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(100, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(32),
                            ),
                            elevation: 4,
                          ),
                               
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
