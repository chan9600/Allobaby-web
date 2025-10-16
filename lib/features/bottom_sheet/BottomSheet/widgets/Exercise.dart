
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/components/bottom_sheet.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/Controller/BottomSheetController.dart';

Column exercise() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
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
            BottomSheetTop(
          image: "assets/bottomsheet/emoji/baby.png",
          text1: "Hi Mummy , Let's",
          text2: "do some exercise!",
          text3: "",
          text6: "Daily Screening",
          text7: "Quick checkups help detect any early signs of concern",
          image2: "assets/bottomsheet/emoji/screening 1.png"),
      Padding(
        padding: EdgeInsets.fromLTRB(20.0, 0, 20, 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Select Exercise that have you done today?".tr,
              style: TextStyle(
                fontSize: 22,
                color: Color(0xffFF626F),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      SizedBox(
        height: 120.0,
        child: 
        GetBuilder<BottomSheetController>(
          init: BottomSheetController(),
            builder: (controller) => 
            
            ListView.separated(
                padding: EdgeInsets.only(left: 10, right: 10),
                separatorBuilder: (BuildContext context, int index) => SizedBox(
                      width: 10,
                    ),
                scrollDirection: Axis.horizontal,
                shrinkWrap: true,
                itemCount: emojiList.length,
                itemBuilder: (BuildContext context, int index) =>
                    OutlinedButton(
                        style: OutlinedButton.styleFrom(
                            side: controller.bottomSheetData["exercises"].contains(index)
                                ? BorderSide(color: getPrimaryColor(context), width: 2)
                                : BorderSide(color: Colors.grey, width: 1),
                            padding: EdgeInsets.all(14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            textStyle: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w500)),
                        onPressed: () =>
                            controller.setbottomSheetDataArray("exercises", index),
                        child: emojiList[index] == "none"
                            ? Center(child: Text("None".tr))
                            : Image.asset(emojiList[index],
                                height: 58, width: 58))),
        )
      
      ),
      SizedBox(
        height: 40,
      ),
    ],
  );
}

List emojiList = [
  'none',
  'assets/bottomsheet/Yoga/yoga.png',
  'assets/bottomsheet/Yoga/extended.png',
  'assets/bottomsheet/Yoga/corpse.png',
  'assets/bottomsheet/Yoga/cobra.png',
  'assets/bottomsheet/Yoga/head.png',
  'assets/bottomsheet/Yoga/chair.png',
  'assets/bottomsheet/Yoga/awkward.png',
  'assets/bottomsheet/Yoga/fish.png',
];

List exerciseList = [
  "None",
  "Yoga",
  "Extended Side Angle",
  "Corpse Pose",
  "Cobra Pose",
  "Head to Knee Pose",
  "Chair Pose",
  "Awkward Pose",
  "Fish Pose",
];
