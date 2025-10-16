import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/data/weekly_summart.dart';

class ToDoPregnancy extends StatelessWidget {
  const ToDoPregnancy({super.key});

  int calculateWeekDifference(DateTime lmpDate) {
  DateTime today = DateTime.now();
  DateTime oldDate = lmpDate;

  int differenceInDays = today.difference(oldDate).inDays;
  int differenceInWeeks = (differenceInDays / 7).floor();

  return differenceInWeeks % 40;
}


  @override
  Widget build(BuildContext context) {

    final mc = Get.find<MainController>();

  if(mc.healthData?.pregnancyStatus == "pregnant" ){
             return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          // Column(
                          //   children: [
                          //     Text(
                          //       // date!.day.toString(),
                          //       calculateWeekDifference(mc.healthData!.lmpDate!).toString(),
                          //       style: TextStyle(fontSize: 26),
                          //     ),
                          //     SizedBox(
                          //       height: 8,
                          //     ),
                          //     Text(
                                
                          //       // monthNames[date!.month-1]
                          //       "Week",
                                
                          //       )
                          //   ],
                          // ),
                          // SizedBox(
                          //   width: 30,
                          // ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "What's up this week ?".tr,
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500),
                                ),
                              const SizedBox(
                                  height: 8,
                                ),
                                Text(
                                    weeklysummary[calculateWeekDifference(mc.healthData!.lmpDate!)].tr,)
                              ],
                            ),
                          )
                        ],
                      )),
                );


}


      return Container();
  }
}