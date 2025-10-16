import 'package:auto_size_text/auto_size_text.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/spacings.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/controllers/subscriptionController.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/Controller/BottomSheetController.dart';
import 'package:savemom/features/signin/controller/signup_controller.dart';




class HealthInfoRight extends StatelessWidget {
  const HealthInfoRight({super.key});
  @override
  Widget build(BuildContext context) {
    final PrimaryColor = Theme.of(context).primaryColor;
    final Black = Colors.black;

    final bottomSheetController = Get.find<BottomSheetController>();
    return GetBuilder<MainController>(
      builder: (controller) {
        if (!controller.isHealthDataLoaded) {
          return _buildSkeletonLoader();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(40),
                        color: Colors.green),
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: Colors.black.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.healthData?.pregnancyStatus ==
                                "notpregnant"
                            ? "Not Pregnant".tr
                            : controller.healthData?.pregnancyStatus ==
                                    "withbaby"
                                ? "Baby Born".tr
                                : controller.healthData?.pregnancyStatus == "pregnant"
                                    ? "Pregnant".tr
                                    : "---".tr,
                        style: TextStyle(
                            fontSize: 18,
                            color: PrimaryColor,
                            fontWeight: FontWeight.w700),
                      ),
                      FittedBox(
                        child: Text("Current Status".tr,
                            style: TextStyle(
                              color: Black.withOpacity(0.6),
                            )),
                      ),
                    ],
                  )
                ],
              ),
            ),
            smallSpacingBox(),
            InkWell(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(40),
                        color: Colors.green),
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: Colors.black.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(() => SizedBox(
                        width: 120,
                        child: AutoSizeText(
                              bottomSheetController.latestActivity.value?.date !=
                                      null
                                  ? DateFormat("dd MMMM yyyy").format(
                                      bottomSheetController
                                          .latestActivity.value!.date!)
                                  : "---",
                                  maxLines: 1,
                              style: TextStyle(
                                  fontSize: 18,
                                  color: PrimaryColor,
                                  fontWeight: FontWeight.w700),
                            ),
                      )),
                      FittedBox(
                        child: Text(
                          "Last Screened".tr,
                          maxLines: 2,
                          style: TextStyle(
                            color: Black.withOpacity(0.6),
                          ),
                          softWrap: true,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
            smallSpacingBox(),
            getDynamicDate(context, controller),
          ],
        );
      },
    );
  }

  Widget _buildSkeletonLoader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSkeletonRow(),
        smallSpacingBox(),
        _buildSkeletonRow(),
        smallSpacingBox(),
        _buildSkeletonRow(),
      ],
    );
  }

  Widget _buildSkeletonRow() {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 120,
              height: 18,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 80,
              height: 14,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget getDynamicDate(BuildContext context, MainController controller) {



          switch (controller.healthData?.pregnancyStatus) {
  case "pregnant":
          return 

                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(40),
                              color: Colors.green),
                          child: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: Colors.black.withValues(alpha: 0.6),
                          ),
                        ),
                        SizedBox(
                          width: 8,
                        ),
                    
                                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            

                            Text(
                                  DateFormat("dd-MM-yyyy").format(
                                    controller.healthData?.edDate ??
                                        DateTime.now(),
                                  ),
                                  style: TextStyle(
                                      fontSize: 18,
                                      color: getPrimaryColor(context),
                                      fontWeight: FontWeight.w700),
                                ),

                    
                    
                            FittedBox(
                              child: Text(
                                "Delivery Date".tr,
                                maxLines: 2,
                                style: TextStyle(
                                  color: Colors.black.withOpacity(0.6),
                                ),
                                softWrap: true,
                                overflow: TextOverflow.visible,
                              ),
                            ),
                          ],
                        )
                      
                      ],
                    );

  case "withbaby":
        return Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(40),
                              color: Colors.green),
                          child: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: Colors.black.withValues(alpha: 0.6),
                          ),
                        ),
                        SizedBox(
                          width: 8,
                        ),
                    
                                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            

                            Text(
                                  DateFormat("dd-MM-yyyy").format(
                                    controller.healthData?.lastDeliveryDate ??
                                        DateTime.now(),
                                  ),
                                  style: TextStyle(
                                      fontSize: 18,
                                      color: getPrimaryColor(context),
                                      fontWeight: FontWeight.w700),
                                ),

                    
                    
                            FittedBox(
                              child: Text(
                                "Delivery Date".tr,
                                maxLines: 2,
                                style: TextStyle(
                                  color: Colors.black.withOpacity(0.6),
                                ),
                                softWrap: true,
                                overflow: TextOverflow.visible,
                              ),
                            ),
                          ],
                        )
                      
                      ],
                    );

  case "notpregnant":

          final lmp_date = controller.healthData!.lmpDate;
          
          final average_cycle = controller.healthData?.averageCycle ?? 28;

          DateTime? ovulationDate;
          if (lmp_date != null) {
            ovulationDate = lmp_date.add(Duration(days: average_cycle ~/ 2));
            controller.healthData?.edDate = ovulationDate;
          }


          return Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(40),
                              color: Colors.green),
                          child: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: Colors.black.withValues(alpha: 0.6),
                          ),
                        ),
                        SizedBox(
                          width: 8,
                        ),
                    
                                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            

                            Text(
                                  DateFormat("dd-MM-yyyy").format(
                                    ovulationDate ??
                                        DateTime.now(),
                                  ),
                                  style: TextStyle(
                                      fontSize: 18,
                                      color: getPrimaryColor(context),
                                      fontWeight: FontWeight.w700),
                                ),

                    
                    
                            FittedBox(
                              child: Text(
                                "Ovulation Date".tr,
                                maxLines: 2,
                                style: TextStyle(
                                  color: Colors.black.withOpacity(0.6),
                                ),
                                softWrap: true,
                                overflow: TextOverflow.visible,
                              ),
                            ),
                          ],
                        )
                      
                      ],
                    );
        
        default:

        return Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(40),
                              color: Colors.green),
                          child: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(
                          width: 8,
                        ),
                    
                                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [


                            GetBuilder<MainController>(
                  builder: (controller) {
                  return
                                      Text( 
                        controller.phone.text.tr,
                        style: TextStyle(
                                      fontSize: 18,
                                      color: getPrimaryColor(context),
                                      fontWeight: FontWeight.w700),
                        
                        );    
              
                  },
                ),
                            

                         

                    
                    
                            FittedBox(
                              child: Text(
                                "Phone Number".tr,
                                maxLines: 2,
                                style: TextStyle(
                                  color: Colors.black.withOpacity(0.6),
                                ),
                                softWrap: true,
                                overflow: TextOverflow.visible,
                              ),
                            ),
                          ],
                        )
                      
                      ],
                    );
      }

  }


}
