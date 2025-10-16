import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/features/signin/controller/signup_controller.dart';
import 'package:savemom/features/signin/signup/Initial/AddressDetails.dart';
import 'package:savemom/features/signin/signup/Initial/InitialDetails.dart';
import 'package:savemom/features/signin/signup/Initial/Widgets/AverageCycleLength.dart';

// ignore: must_be_immutable
  class LastCycleUI extends StatelessWidget {
  late DateTime startDate;
  final _formKey = GlobalKey<FormState>();

  LastCycleUI({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = getPrimaryColor(context);
    var width = MediaQuery.of(context).size.width;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32),
          
          child: Center(
            child: SizedBox(
              width:width<600? double.infinity:600,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              
              
                  const SizedBox(height: 32),
                  Text(
                    "Pregnancy Status".tr,
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Please provide your last cycle or delivery details".tr,
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    "Select Last cycle Date".tr,
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  GetBuilder<Signupcontroller>(
                    init: Signupcontroller(),
                    builder: (controller) => Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          if (controller.pregnancyStatus != controller.pregnancyStatusList[2]) ...[
                            TextFormField(
                              readOnly: true,
                              controller: controller.lmpDate,
                              onTap: () {
                                controller.edDate.text = "";
                                showDatePicker(
                                  context: context,
                                  initialDate:
                                  controller.pregnancyStatus=="pregnant"?
                                   DateTime.now().subtract(const Duration(days: 30))
                                   :DateTime.now(),
              
                                  firstDate: DateTime.now().subtract(const Duration(days: 305)),
                                  lastDate:                               controller.pregnancyStatus=="pregnant"?
                                   DateTime.now().subtract(const Duration(days: 30))
                                   :DateTime.now(),
                                ).then((selectedDate) {
                                  controller.lmpDateTime = selectedDate;
                                  if (selectedDate != null) {
                                    controller.lmpDate.text = DateFormat('dd-MM-yyyy').format(selectedDate.toLocal());
                                    DateTime eddate = selectedDate.add(Duration(days: 280));
                                    controller.edDate.text = DateFormat('dd-MM-yyyy').format(eddate.toLocal());
                                    controller.edDateTime = eddate;
                                    controller.update();
                                  }
                                });
                              },
                              decoration: InputDecoration(
                                labelText: "LMP Date".tr,
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter LMP Date'.tr;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                          ],
                          if (controller.pregnancyStatus == "pregnant" && controller.edDate.text != "")
                            Column(
                              children: [
                                TextField(
                                  enabled: false,
                                  controller: controller.edDate,
                                  decoration: InputDecoration(
                                    labelText: "ED Date".tr,
                                    border: OutlineInputBorder(),
                                  ),
                                  keyboardType: TextInputType.number,
                                ),
                                const SizedBox(height: 20),
                              ],
                            ),
                          if (controller.pregnancyStatus == controller.pregnancyStatusList[0]) ...[
                            TextFormField(
                              readOnly: true,
                              controller: TextEditingController(text:controller.avgLengthOfCycles.toString()),
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AverageCycleLength(),
                                );
                              },
                              decoration: InputDecoration(
                                labelText: "Average Length of Cycles".tr,
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please Average Cycle Length'.tr;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                          ],
                          if (controller.pregnancyStatus == controller.pregnancyStatusList[2]) ...[
                            TextFormField(
                              readOnly: true,
                              controller: controller.dateofdelivery,
                              onTap: () {
                                controller.edDate.text = "";
                                showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime.now(),
                                ).then((selectedDate) {
                                  if (selectedDate != null) {
                                    controller.dateOfDeliveryTime = selectedDate;
                                    controller.dateofdelivery.text = DateFormat('dd-MM-yyyy').format(selectedDate.toLocal());
                                  }
                                });
                              },
                              decoration: InputDecoration(
                                labelText: "Date of delivery".tr,
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter Delivery Date'.tr;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                          ],
                        ],
                      ),
                    ),
                  ),
                  // const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                   Spacer(),
                     Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            // Get.to(() => AddressDetails(), transition: Transition.rightToLeft);
                            Get.to(() => InitialDetails(), transition: Transition.rightToLeft);
              
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(100, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(32),
                            ),
                          ),
                          child: Text(("Continue".tr).toUpperCase()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

}
