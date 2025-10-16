import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/components/bottom_sheet.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/Controller/BottomSheetController.dart';

Widget emojiPage(context) {
  final PrimaryColor = Theme.of(context).primaryColor;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [Container(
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
          text1: "How are you feeling? Lets",
          text2: "do a quick check-up!",
          text3: "",
          text6: "Daily Screening",
          text7: "Quick checkups help detect any early signs of concern",
          image2: "assets/bottomsheet/emoji/screening 1.png"),
      Padding(
        padding: EdgeInsets.fromLTRB(20.0, 0, 20, 0),
        child: Text(
          "How do you feel today?".tr,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            color: PrimaryColor
          ),
        ),
      ),
      SizedBox(height: 15,),
      Center(
        child: SizedBox(
            height: 120.0,
            child: ListView.separated(
                padding: EdgeInsets.only(left: 10, right: 10),
                separatorBuilder: (BuildContext context, int index) => SizedBox(
                      width: 10,
                    ),
                scrollDirection: Axis.horizontal,
                shrinkWrap: true,
                itemCount: emojiList.length,
                itemBuilder: (BuildContext context, int index) =>
                    emojis(index, context))),
      ),
      SizedBox(
        height: 40,
      ),
    ],
  );
}

Widget emojis(int index, BuildContext context) {
  final PrimaryColor = Theme.of(context).primaryColor;
  final Black = Colors.black;

  var val = emojiList[index].title;

  return GetBuilder<BottomSheetController>(
      init: BottomSheetController(),
      builder: (controller) => TextButton(
          style: TextButton.styleFrom(
              padding: EdgeInsets.all(14),
              shape: controller.bottomSheetData["feeling"] == val
                  ? RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      side: BorderSide(color: PrimaryColor, width: 1.5))
                  : RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      side: BorderSide(color: Colors.grey, width: 1.5)),
              textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
          onPressed: () {
            controller.setBottomSheetData("feeling", val);
          },
          child: Column(
            children: [
              Image.asset(emojiList[index].emoji, height: 58, width: 58),
              SizedBox(
                height: 10,
              ),
              Text(
                emojiList[index].title.tr,
                style: TextStyle(
                    color: controller.bottomSheetData["feeling"] == val
                        ? PrimaryColor
                        : Black),
              ),
            ],
          )));
}

List<Emojis> emojiList = [
  Emojis(title: 'Good', emoji: 'assets/bottomsheet/emoji/good.png'),
  Emojis(title: 'Happy', emoji: 'assets/bottomsheet/emoji/happy.png'),
  Emojis(title: 'Cool', emoji: 'assets/bottomsheet/emoji/cool.png'),
  Emojis(title: 'Smile', emoji: 'assets/bottomsheet/emoji/smile.png'),
  Emojis(title: 'Angry', emoji: 'assets/bottomsheet/emoji/angry.png')
];

class Emojis {
  String title;
  String emoji;
  Emojis({required this.title, required this.emoji});
}
