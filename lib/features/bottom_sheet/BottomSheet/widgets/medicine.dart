import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/components/bottom_sheet.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/Controller/BottomSheetController.dart';

Column medicine(context) {
  final PrimaryColor = Theme.of(context).primaryColor;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,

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
          image: "assets/bottomsheet/Medicine/baby.png",
          text1: "Time for your Daily",
          text2: "tablets, Mommy",
          text3: "",
          text6: "Tablet Reminder",
          text7: "Supplements aid baby's growth and your health",
          image2: "assets/bottomsheet/Medicine/Simplification.png"),
      Padding(
        padding: EdgeInsets.fromLTRB(20.0, 10, 20, 0),
        child: Text(
          "Select tablets that you have taken".tr,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            color:  PrimaryColor
          ),
        ),
      ),
      SizedBox(height: 15,),
      Center(
        child: SizedBox(
            height: 120.0,
            child: ListView.separated(
                separatorBuilder: (BuildContext context, int index) => SizedBox(
                      width: 10,
                    ),
                scrollDirection: Axis.horizontal,
                shrinkWrap: true,
                itemCount: medicineList.length,
                itemBuilder: (BuildContext context, int index) =>
                    medicineListView(index, context))),
      ),
    ],
  );
}

Widget medicineListView(int index, context) {
  final PrimaryColor = Theme.of(context).primaryColor;
  final darkGrey2 = Colors.grey[600];

  String val = medicineList[index].title;
  return GetBuilder<BottomSheetController>(
      init: BottomSheetController(),
      builder: (controller) => OutlinedButton(
          style: OutlinedButton.styleFrom(
              side: controller.bottomSheetData["tabletsTaken"].contains(val)
                  ? BorderSide(color: PrimaryColor, width: 1.5)
                  : null,
              padding: EdgeInsets.all(14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
          onPressed: () =>
              controller.setbottomSheetDataArray("tabletsTaken", val),
          child: Column(
            children: [
              Image.asset(medicineList[index].medicine, height: 58, width: 58),
              SizedBox(
                height: 10,
              ),
              Text(
                medicineList[index].title.tr,
                style: TextStyle(
                    color:
                        controller.bottomSheetData["tabletsTaken"].contains(val)
                            ? PrimaryColor
                            : darkGrey2),
              ),
            ],
          )));
}

List<MedicineClass> medicineList = [
  // MedicineClass(
  //     title: 'Vitamin C', medicine: 'assets/bottomsheet/Medicine/drug.png'),
  MedicineClass(
      title: 'Folic Acid', medicine: 'assets/bottomsheet/Medicine/drug.png'),
  // MedicineClass(
  //     title: 'Zinc', medicine: 'assets/bottomsheet/Medicine/vitamins.png'),
  MedicineClass(
      title: 'Iron', medicine: 'assets/bottomsheet/Medicine/vitamins.png'),
  MedicineClass(
      title: 'Calcium', medicine: 'assets/bottomsheet/Medicine/vitamins.png'),
  MedicineClass(
      title: 'Other', medicine: 'assets/bottomsheet/Medicine/drug.png'),
  // MedicineClass(
  //     title: 'Anti Viral', medicine: 'assets/bottomsheet/Medicine/vitamin.png'),
];

class MedicineClass {
  String title;
  String medicine;
  MedicineClass({required this.title, required this.medicine});
}
