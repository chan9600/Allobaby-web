// ignore_for_file: sort_child_properties_last

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/components/bottom_sheet.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/Controller/BottomSheetController.dart';
import 'package:savemom/features/signin/controller/signup_controller.dart';

Widget waterCount(context) {
  final PrimaryColor = Theme.of(context).primaryColor;
  final ctrl=Get.put(Signupcontroller());
  
  return GetBuilder<BottomSheetController>(
      init: BottomSheetController(),
      builder: (controller) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(10),
                child: Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    BottomSheetTop(
                      image: "assets/bottomsheet/water/baby.png",
                      image2: "assets/bottomsheet/water/drop.png",
                      text1: "${ctrl.greeting}, Mummy!",
                      text2: "I'm growing Strong today",
                      text3: "Thanks to you",
                      text6: "Hydration Reminder",
                      text7: "Sta",
                      text4: "Can you drink a glass",
                      text5: "of water for me",
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(20.0, 10, 20, 15),
                      child: Text(
                        "How many Glass of water have you drunk today?".tr,
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            color: PrimaryColor),
                      ),
                    ),
                    Center(
                      child: SizedBox(
                          height: 38.0,
                          child: ListView.separated(
                              separatorBuilder:
                                  (BuildContext context, int index) => SizedBox(
                                        width: 4,
                                      ),
                              physics: NeverScrollableScrollPhysics(),
                              scrollDirection: Axis.horizontal,
                              shrinkWrap: true,
                              itemCount:
                                  controller.bottomSheetData["glassOfWater"],
                              itemBuilder: (BuildContext context, int index) =>
                                  SizedBox(
                                    height: 38,
                                    width: 38,
                                    child: Image.asset(
                                      'assets/bottomsheet/water/glass-of-water.png',
                                    ),
                                  ))),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Column(
                      children: [
                        Text(
                          " ${controller.bottomSheetData["glassOfWater"]} Glass ".tr,
                          style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: PrimaryColor),
                        ),
                        Slider(
                          value: controller.bottomSheetData["glassOfWater"]
                              .toDouble(),
                          onChanged: (value) {
                            var v = value.round();
                            controller.setBottomSheetData("glassOfWater", v);
                          },
                          min: 0,
                          max: 8,
                          divisions: 8,
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 20,
                    ),
                  ],
                ),
              ),
            ],
          ));
}
