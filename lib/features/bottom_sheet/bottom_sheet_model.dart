import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/controllers/AllobotController.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/allobot/allobot.dart';
import 'package:savemom/features/babycry/allocry_home.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/BottomQuestion.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/Controller/BottomSheetController.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/widgets/emoji.dart';

Widget _buildHeader() {
  return Container(
    // padding: EdgeInsets.symmetric(vertical: 15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.1),
          spreadRadius: 1,
          blurRadius: 10,
        ),
      ],
    ),
    child: Column(
      children: [
        // Container(
        //   width: 40,
        //   height: 5,
        //   decoration: BoxDecoration(
        //     color: Colors.grey[300],
        //     borderRadius: BorderRadius.circular(10),
        //   ),
        // ),
        // SizedBox(height: 15),
        Text(
          'Allobot'.tr,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: PrimaryColor,
          ),
        ),
        Text(
          'Your Maternal AI Assistant'.tr,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),
      ],
    ),
  );
}

Widget _buildIntroSection() {
  return Card(
    elevation: 0,
    color: Colors.pink[50],
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome to Allobot!'.tr,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: PrimaryColor,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'I`m here to support you through your maternal journey. Ask me anything about pregnancy, childbirth, or early motherhood.'.tr
                .tr,
            style: TextStyle(fontSize: 14),
          ),
        ],
      ),
    ),
  );
}

Widget _buildWhatToAskSection() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'What You Can Ask Me:'.tr,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: PrimaryColor,
        ),
      ),
      SizedBox(height: 10),
      Wrap(
        spacing: 10,
        runSpacing: 5,
        children: [
          _buildAskItem(Icons.favorite, 'Pregnancy health tips'.tr),
          _buildAskItem(Icons.restaurant, 'Nutrition advice'.tr),
          _buildAskItem(Icons.child_care, 'Baby care basics'.tr),
          _buildAskItem(Icons.calendar_today, 'Trimester milestones'.tr),
        ],
      )
    ],
  );
}

Widget _buildAskItem(IconData icon, String text) {
  return GetBuilder<Allobotcontroller>(
    builder: (controller) {
      return InkWell(
        onTap: () {
          Get.to(() => Allobot());
          controller.input.text = text;
          controller.converseWithAI();
        },
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Container(
            padding: EdgeInsets.all(5),
            // Remove the fixed width and let the container auto-fit its child
            constraints:
                BoxConstraints(maxWidth: Get.width), // Prevent overflow
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey),
            ),
            child: Row(
              mainAxisSize: MainAxisSize
                  .min, // Ensures the Row only takes up as much space as needed
              children: [
                Icon(icon, color: accentColor, size: 20),
                SizedBox(width: 10),
                Text(text.tr, style: TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Widget _buildChatSection() {
  // Placeholder for chat messages
  return Container(
    padding: EdgeInsets.symmetric(vertical: 10),
    child: Text(
      'Your conversation will appear here...'.tr,
      style: TextStyle(
        fontSize: 14,
        color: Colors.grey[600],
        fontStyle: FontStyle.italic,
      ),
    ),
  );
}

Widget _buildInputSection() {
  return Container(
    padding: EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.1),
          spreadRadius: 1,
          blurRadius: 10,
          offset: Offset(0, -5),
        ),
      ],
    ),
    child: GetBuilder(
        init: Allobotcontroller(),
        builder: (controller) => Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller.input,
                    decoration: InputDecoration(
                      hintText: 'Ask Allobot...'.tr,
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                controller.aithinking
                    ? CircularProgressIndicator()
                    : Container(
                        decoration: BoxDecoration(
                          color: PrimaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: Icon(Icons.send, color: Colors.white),
                          onPressed: () {
                            controller.converseWithAI(true);
                          },
                        ),
                      ),
              ],
            )),
  );
}

Widget _buildInputSectionMic(context) {
  return Container(
    padding: EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.1),
          spreadRadius: 1,
          blurRadius: 10,
          offset: Offset(0, -5),
        ),
      ],
    ),
    child: GetBuilder(
        init: Allobotcontroller(),
        builder: (controller) => Row(
              children: [
                Expanded(
                  child: TextField(
                    onTap: () {
                      Get.to(Allobot());
                    },
                    controller: controller.input,
                    decoration: InputDecoration(
                      hintText: 'Ask Allobot...'.tr,
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    ),
                  ),
                ),
                SizedBox(width: 10),

                Container(
                  decoration: BoxDecoration(
                    color: getPrimaryColor(context),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(Icons.mic, color: Colors.white),
                    onPressed: () {
                      Navigator.pop(context);
                      // showModalBottomSheet(
                      //       shape: RoundedRectangleBorder(
                      //         borderRadius:
                      //             BorderRadius.vertical(top: Radius.circular(12.0)),
                      //       ),
                      //       context: context,
                      //       builder: (BuildContext context) => Container(
                      //             height: Get.height / 2,
                      //             child:
                      //             bottomQuestionSheet(context, 6),
                      //             // Text("Hi")

                      //           ));

                      Get.to(() => Crytellhome());
                    },
                  ),
                ),

                // SizedBox(width: 10),
                // controller.aithinking?CircularProgressIndicator():Container(
                //   decoration: BoxDecoration(
                //     color: PrimaryColor,
                //     shape: BoxShape.circle,
                //   ),
                //   child: IconButton(

                //     icon: Icon(Icons.send, color: Colors.white),
                //     onPressed:(){controller.converseWithAI(true);},
                //   ),
                // ),
              ],
            )),
  );
}

showAllobotModalWithEmoji(BuildContext context) {
  MainController controller = Get.put(MainController());

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) {
      final PrimaryColor = Theme.of(context).primaryColor;

      return DraggableScrollableSheet(
        // initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.99,
        builder: (BuildContext context, ScrollController scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              children: [
                // Simple header implementation
                Container(
                  padding: EdgeInsets.all(16),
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
                    controller: scrollController,
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    children: [
                      // Intro section

                      _buildHeader(),

                      // Emoji section
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.fromLTRB(20.0, 10, 20, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Text(
                                //   "Hi Patient",
                                //   style: TextStyle(
                                //     fontSize: 24,
                                //     fontWeight: FontWeight.w700,
                                //   ),
                                // ),
                                SizedBox(height: 10),
                                Text(
                                  "How do you feel today ?".tr,
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: PrimaryColor),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            height: 120.0,
                            margin: EdgeInsets.symmetric(vertical: 20),
                            child: GetBuilder<BottomSheetController>(
                              builder: (controller) => ListView.separated(
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                scrollDirection: Axis.horizontal,
                                separatorBuilder: (context, index) =>
                                    SizedBox(width: 10),
                                itemCount: emojiList.length,
                                itemBuilder: (context, index) {
                                  final item = emojiList[index];
                                  final isSelected =
                                      controller.bottomSheetData["feeling"] ==
                                          item.title;

                                  return TextButton(
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.all(14),
                                      shape: isSelected
                                          ? RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                              side: BorderSide(
                                                color: Theme.of(context)
                                                    .primaryColor,
                                                width: 1.5,
                                              ),
                                            )
                                          : null,
                                    ),
                                    onPressed: () {
                                      controller.setBottomSheetData(
                                          "feeling", item.title);
                                      Navigator.pop(context);

                                      showModalBottomSheet(
                                          isScrollControlled: true,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.vertical(
                                                top: Radius.circular(12.0)),
                                          ),
                                          context: context,
                                          builder: (BuildContext context) =>
                                              SizedBox(
                                                height: Get.height / 1.2,
                                                child: bottomQuestionSheet(
                                                    context, 1),
                                                // Text("Hi")
                                              ));
                                    },
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Image.asset(
                                          item.emoji,
                                          height: 58,
                                          width: 58,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return Icon(Icons.error);
                                          },
                                        ),
                                        SizedBox(height: 10),
                                        Text(
                                          item.title.tr,
                                          style: TextStyle(
                                            color: isSelected
                                                ? Theme.of(context).primaryColor
                                                : Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),

                      _buildIntroSection(),

                      SizedBox(height: 20),

                      _buildWhatToAskSection(),
                    ],
                  ),
                ),

                // Input section
                _buildInputSectionMic(context)
              ],
            ),
          );
        },
      );
    },
  );
}
