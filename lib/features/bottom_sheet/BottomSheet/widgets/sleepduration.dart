
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/components/bottom_sheet.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/Controller/BottomSheetController.dart';

sleepDuration(BuildContext context, 
// BottomSheetController controller
) {

  final PrimaryColor = Theme.of(context).primaryColor;

    return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.start,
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
          text1: "Hi Mummy , when",
          text2: "did you wake up today?",
          text3: "",
          text6: "Daily Screening",
          text7: "Quick checkups help detect any early signs of concern",
          image2: "assets/bottomsheet/emoji/screening 1.png"),
        GetBuilder<BottomSheetController>(
          init: BottomSheetController(),
          builder: (controller) => 
        Padding(
          padding: EdgeInsets.fromLTRB(20.0, 10, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(
                "Sleep Duration".tr,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: Color(0xffFF626F)
                ),
              ),
              SizedBox(height: 15,),
              Column(
                children: [
                  Text(
                    "${controller.bottomSheetData["sleepDuration"]} Hrs",
                    // controller.sleepDuration.value,
                    style: TextStyle(
                        fontSize: 20,
                        color: PrimaryColor,
                        fontWeight: FontWeight.bold),
                  ),
        
                 
                  SizedBox(
                    height: 18,
                  ),
                  Row(
                    children: [
                      Flexible(
                        child: TextFormField(
                          readOnly: true,
                          controller: controller.bedtime,
                          onTap: () {
                            showTimePicker(
                                    context: context, initialTime: TimeOfDay.now())
                                .then((selectedTime) {
                              print(selectedTime);
                              final localization =
                                  MaterialLocalizations.of(context);
        
        
                              var i = localization.formatTimeOfDay(selectedTime!);
                              controller.setBottomSheetData("bedTime", i);
                              controller.bedtime.text = i;
                              controller.selectedBedTime = selectedTime;
        
                              print(i);
                              controller.update();
                              print(i);
                              
                              
                              // controller.SleepDurationHrs();
                            });
             
                          },
                          decoration: InputDecoration(
                              labelText: "Bed Time".tr, border: OutlineInputBorder()),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter Date of Birth'.tr;
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(
                        width: 12,
                      ),
                      Flexible(
                        child: TextFormField(
                          readOnly: true,
                          controller: controller.waketime,
                          onTap: () {
                         
                            showTimePicker(
                                    context: context, initialTime: TimeOfDay.now())
                                .then((selectedTime) {
                              final localization =
                                  MaterialLocalizations.of(context);
        
                              if(controller.bedtime.text.isEmpty){
                                Fluttertoast.showToast(msg: "Please Select Bed Time");
                                return;
                              }
        
                          if(selectedTime!=null) {
                            
                          
        
        
                        controller.waketime.text =
                        localization.formatTimeOfDay(selectedTime);
        
                        controller.selectedWakeTime = selectedTime;
        
                        print(controller.waketime.text);
        
                        controller.setBottomSheetData("wakeUpTime", localization.formatTimeOfDay(selectedTime));
                    controller.setBottomSheetData("sleepDuration",calculateHoursBetween(controller.bedtime.text, controller.waketime.text));
        
        
        
                          }
                       
                            });
                          },
                          decoration: InputDecoration(
                              labelText: "Wake Up Time".tr,
                              border: OutlineInputBorder()),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter Date of Birth'.tr;
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(
                height: 34,
              ),
            ],
          ),
        )
        ),
      ],
    );
  
  }



int calculateHoursBetween(String startTimeString, String endTimeString) {
  // Parse strings into DateTime objects
   DateFormat formatter = DateFormat('h:mm a');
   DateTime startTime = formatter.parse(startTimeString);
   DateTime endTime = formatter.parse(endTimeString);

  // Handle cases where endTime is earlier than startTime (next day)
  if (endTime.isBefore(startTime)) {
    endTime = endTime.add(Duration(days: 1));
  }

  // Calculate the difference in hours
  final difference = endTime.difference(startTime);
  return difference.inHours;
}

