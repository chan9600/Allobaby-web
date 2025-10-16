
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/components/bottom_sheet.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/Controller/BottomSheetController.dart';

Widget symptoms(BuildContext context) {

  final PrimaryColor = Theme.of(context).primaryColor;
  return 
  Column(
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
          text1: "Are you feeling ",
          text2: "well Mom?",
          text3: "",
          text6: "Daily Screening",
          text7: "Quick checkups help detect any early signs of concern",
          image2: "assets/bottomsheet/emoji/screening 1.png"),


      GetBuilder<BottomSheetController>(
        init: BottomSheetController(),
        builder: (controller) => 
      Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.0, 20, 20, 15),
              child: Text(
                "Do you have any of these Symptoms?".tr,
                style: TextStyle(
                  fontSize: 22,
                  color: Color(0xffFF626F),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(
                height: 120.0,
                child: 
              
                  ListView.separated(
                    padding:const EdgeInsets.only(left: 10, right: 10),
                    separatorBuilder: (BuildContext context, int index) => const SizedBox(
                      width: 10,
                    ),
                    scrollDirection: Axis.horizontal,
                    shrinkWrap: true,
                    itemCount: symptomsList.length,
                    itemBuilder: (BuildContext context, int index) =>
                        OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: controller.bottomSheetData["symptoms"].contains(symptomsList[index].title)
                                  ?  BorderSide(color: PrimaryColor, width: 1.5)
                                  : null,
                              padding:const EdgeInsets.all(14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                            ),
                            onPressed: () => 
                            controller.setbottomSheetDataArray(
                                "symptoms", symptomsList[index].title),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8.0),
                                    color: controller.bottomSheetData["symptoms"].contains(symptomsList[index].title)
                                            ? PrimaryColor
                                            : Colors.grey,
                                  ),
                                  child: Image.asset(
                                    symptomsList[index].image,
                                    height: 48,
                                    width: 48,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(
                                  height: 8,
                                ),
                                Text(
                                  symptomsList[index].title.tr,
                                  style: TextStyle(
                                      color: controller.bottomSheetData["symptoms"].contains(symptomsList[index].title)
                                          ? PrimaryColor
                                          : Colors.black),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            )),
                  ),
                ),
           const SizedBox(
              height: 40,
            ),
          ])
      
      ),
    ],
  );
}

List<Symptoms> symptomsList = [
  Symptoms(title: 'Normal', image: 'assets/symptoms/normal.png'),
  Symptoms(
      title: 'Body pain', image: 'assets/symptoms/boad_pain.png'),
  Symptoms(
      title: 'Burning Stomach',
      image: 'assets/symptoms/burning_in_stomach.png'),
  Symptoms(
      title: 'Cold cough', image: 'assets/symptoms/cold_cough.png'),
  Symptoms(
      title: 'Dizziness', image: 'assets/symptoms/dizziness.png'),
  Symptoms(
      title: 'Headache', image: 'assets/symptoms/headache.png'),
  Symptoms(title: 'Vomiting', image: 'assets/symptoms/vomiting.png')
];

class Symptoms {
  String title;
  String image;
  Symptoms({required this.title, required this.image});
}
