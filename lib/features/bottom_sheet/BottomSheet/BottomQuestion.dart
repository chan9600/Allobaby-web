import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/Controller/BottomSheetController.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/widgets/Exercise.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/widgets/emoji.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/widgets/medicine.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/widgets/sleepduration.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/widgets/symptoms.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/widgets/watercount.dart';

Widget bottomQuestionSheet(BuildContext context, int i, {DateTime? selectedDate}){

  PageController pageController = PageController(initialPage: i);
  BottomSheetController mc = Get.put(BottomSheetController());
  mc.currpage = (i);

  return
  GetBuilder<BottomSheetController>(
    init: BottomSheetController(),
    builder: (controller) =>
   Stack(
    alignment: Alignment.bottomCenter,
children: [
        PageView(
          controller: pageController,
          onPageChanged: (index) {
            controller.pageChanged(index);
          },
          children: [
          emojiPage(context),
          exercise(),
          waterCount(context),
          medicine(context),
          sleepDuration(context),
          symptoms(context),
          ]),
        if(selectedDate == null)
          Container(
            padding: EdgeInsets.only(top: 6.0, left: 20, right: 20, bottom: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
          Visibility(
                        visible: controller.currpage<6,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.fromLTRB(24, 8, 24, 8),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          textStyle: TextStyle(color: Colors.black),
                        ),
                        onPressed: () {

                          pageController.previousPage(duration: Duration(milliseconds: 300), curve: Curves.easeInOut);

                        },
                        child: Text("BACK".tr),
                      ),
                    ),

                        
                        Visibility(
                            visible: controller.currpage<6,
                          child: 
                          SizedBox()
                          
          
                        ),

                        

                          if(controller.currpage==5)
                          Visibility(
                            visible: controller.currpage==5,
                            child: ElevatedButton(
                              child: Text("Finish".tr),
                              onPressed: () async {
                              Loadingbar.use("Updating Daily Screening".tr, () async {
                               await controller.updateDailyScreening();

                              });

           


                                // Navigator.pop(context);
                                
                              },
                              ),),
                          

                  
                    
                    if(controller.currpage <5 )
                    (
                    ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.fromLTRB(24, 8, 24, 8),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          textStyle: TextStyle(color: Colors.white),
                        ),
                        onPressed: () {
                          print(controller.currpage);
                          if(controller.currpage<5) {
                            pageController.nextPage(
                                  duration: Duration(milliseconds: 300),
                                  curve: Curves.easeInOut);
                          }
                    
                    
                                      
                        },
                        child: Text("NEXT".tr),
                    ))
        ],),
          )

],
  )
  );


    }


    