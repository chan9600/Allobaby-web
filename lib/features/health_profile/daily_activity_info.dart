import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/requests/dailyApi.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/BottomQuestion.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/widgets/emoji.dart';
import 'package:savemom/model/daily_activity.dart';
import 'package:skeletonizer/skeletonizer.dart';

class DailyActivityInfo extends StatelessWidget {

  DateTime selectedDate;

  DailyActivityInfo({super.key, required this.selectedDate});

  final Map<String, Emojis> emojiList = {
    "Good": Emojis(title: 'Good', emoji: 'assets/bottomsheet/emoji/good.png'),
    "Happy": Emojis(title: 'Happy', emoji: 'assets/bottomsheet/emoji/happy.png'),
    "Cool": Emojis(title: 'Cool', emoji: 'assets/bottomsheet/emoji/cool.png'),
    "Smile": Emojis(title: 'Smile', emoji: 'assets/bottomsheet/emoji/smile.png'),
    "Angry": Emojis(title: 'Angry', emoji: 'assets/bottomsheet/emoji/angry.png')
  };

  

  final Map<String, String> exerciseList = {
    "Yoga": 'assets/bottomsheet/Yoga/yoga.png',
    "Head to Knee Pose": 'assets/bottomsheet/Yoga/head.png',
    "Extended Side Angle": 'assets/bottomsheet/Yoga/extended.png',
    "Corpse Pose": 'assets/bottomsheet/Yoga/corpse.png',
    "Cobra Pose": 'assets/bottomsheet/Yoga/cobra.png',
    "Chair Pose": 'assets/bottomsheet/Yoga/chair.png',
    "Awkward Pose": 'assets/bottomsheet/Yoga/awkward.png',
    "Fish Pose": 'assets/bottomsheet/Yoga/fish.png',
    "none": 'assets/bottomsheet/Yoga/yoga.png',
  };

  final Map<String, String> medicineList = {
    "Folic Acid": 'assets/bottomsheet/Medicine/drug.png',
    "Iron": 'assets/bottomsheet/Medicine/vitamin.png',
    "Calcium": 'assets/bottomsheet/Medicine/vitamins.png',
    "Other": 'assets/bottomsheet/Medicine/drug.png',
  };

  final Map<String, String> symptomsList = {
    "Normal": 'assets/symptoms/normal.png',
    "Body pain": 'assets/symptoms/boad_pain.png',
    "Burning Stomach": 'assets/symptoms/burning_in_stomach.png',
    "Cold cough": 'assets/symptoms/cold_cough.png',
    "Dizziness": 'assets/symptoms/dizziness.png',
    "Headache": 'assets/symptoms/headache.png',
    "Vomiting": 'assets/symptoms/vomiting.png'
  };

  @override
  Widget build(BuildContext context) {
    final black = Colors.black;
    final primaryColor = Theme.of(context).primaryColor;

    return FutureBuilder(
        future: Dailyapi.getDailyActivity(
          Userapi.getUserID()!,
          selectedDate.toIso8601String(),
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return CircularProgressIndicator();
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}".tr));
          }
          if (!snapshot.hasData) {
            return Container();
          }

          final data = snapshot.data;
          if (data == null || data.item == null) {
            return Center(child: Text("No data available".tr));
          }

          final activity = DailyActivity.fromJson(data.item);

          return ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              const SizedBox(height: 8),
              _buildMoodCard(activity, black, context),
              const SizedBox(height: 8),
              _buildExerciseCard(activity, black, primaryColor,context),
              const SizedBox(height: 8),
              _buildWaterCard(activity, black, primaryColor, context),
              const SizedBox(height: 8),
              _buildMedicineCard(activity, black, primaryColor, context),
              const SizedBox(height: 8),
              _buildSleepCard(activity, black, primaryColor, context),
              const SizedBox(height: 8),
              _buildSymptomsCard(activity, black, primaryColor, context),
            ],
          );
        },
      );
    
  }

  Widget _buildMoodCard(DailyActivity activity, Color black, BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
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
                  context, 0, selectedDate: selectedDate),
            ));
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          width: double.infinity,
          child: Column(
            children: [
             Text(
                "Mood".tr,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.black),
              ),
              const SizedBox(height: 16),
              Image.asset(
                emojiList[activity.feeling]?.emoji ?? emojiList["Good"]!.emoji,
                height: 58,
                width: 58,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseCard(DailyActivity activity, Color black, Color primaryColor, BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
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
                  context, 1, selectedDate: selectedDate),
            ));
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Exercise".tr,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: black),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, color: black, size: 18),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${activity.exercises?.length ?? 0}/8",
                        style: TextStyle(fontSize: 18, color: primaryColor),
                      ),
                      Text("Achieved".tr, style: TextStyle(color: primaryColor)),
                    ],
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: SizedBox(
                      height: 28.0,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: true,
                        itemCount: activity.exercises?.length ?? 0,
                        itemBuilder: (context, i) => Image.asset(
                          exerciseList[activity.exercises?[i]] ?? exerciseList["none"]!,
                          height: 38,
                          width: 38,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWaterCard(DailyActivity activity, Color black, Color primaryColor, BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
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
                  context, 2,
                  selectedDate: selectedDate
                  ),
            ));
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          width: double.infinity,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Glass of water".tr,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: black),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, color: black, size: 18),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${activity.glassOfWater}/8",
                        style: TextStyle(fontSize: 18, color: primaryColor),
                      ),
                      Text("Achieved".tr, style: TextStyle(color: primaryColor)),
                    ],
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: SizedBox(
                      height: 28.0,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: true,
                        itemCount: activity.glassOfWater ?? 0,
                        itemBuilder: (context, index) => Image.asset(
                          "assets/bottomsheet/water/glass-of-water.png",
                          height: 38,
                          width: 38,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMedicineCard(DailyActivity activity, Color black, Color primaryColor, BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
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
                  context, 3, selectedDate: selectedDate),
            ));
        },

        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Medicine".tr,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: black),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, color: black, size: 18),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${activity.medicine?.length ?? 0}/4",
                        style: TextStyle(fontSize: 18, color: primaryColor),
                      ),
                      Text("Achieved".tr, style: TextStyle(color: primaryColor)),
                    ],
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: SizedBox(
                      height: 28.0,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: true,
                        itemCount: activity.medicine?.length ?? 0,
                        itemBuilder: (context, index) => Image.asset(
                          medicineList[activity.medicine?[index]] ?? medicineList["Other"]!,
                          height: 38,
                          width: 38,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSleepCard(DailyActivity activity, Color black, Color primaryColor, BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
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
                  context, 4, selectedDate: selectedDate),
            ));

        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Sleep Duration".tr,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: black),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, color: black, size: 18),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                "${activity.sleepDuration} Hours".tr,
                style: TextStyle(fontSize: 18, color: primaryColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSymptomsCard(DailyActivity activity, Color black, Color primaryColor, BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        width: double.infinity,
        child: InkWell(
          onTap: () {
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
                  context, 5, selectedDate: selectedDate),
            ));
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Symptoms".tr,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: black),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, color: black, size: 18),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${activity.symptoms?.length ?? 0}/6",
                        style: TextStyle(fontSize: 18, color: primaryColor),
                      ),
                    ],
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: SizedBox(
                      height: 28.0,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: true,
                        itemCount: activity.symptoms?.length ?? 0,
                        itemBuilder: (context, index) => Container(
                          padding: const EdgeInsets.all(4),
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(40),
                          ),
                          child: Image.asset(
                            symptomsList[activity.symptoms?[index]] ?? symptomsList["Normal"]!,
                            color: Colors.white,
                            height: 38,
                            width: 38,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
