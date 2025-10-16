import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:savemom/Config/Colors.dart';

import 'package:savemom/Config/global_config.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/health_profile/heath_monitoring.dart';

class PregnancyCountdown extends StatelessWidget {
  const PregnancyCountdown({super.key});

@override
Widget build(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(16.0),
    child: GetBuilder<MainController>(
      builder: (controller) {
        final primaryColor = getPrimaryColor(context);

        if (controller.gender!="female" ||controller.healthData == null) {
          return renderUserImage(controller.image, 70);
        }

        final healthData = controller.healthData!;
        int totalDays = 1;
        int daysPassed = 0;
        int daysRemaining = 0;
        double progress = 0.0;

        final now = DateTime.now();

        switch (healthData.pregnancyStatus) {
          case "notpregnant":
            totalDays = healthData.averageCycle?.toInt() ?? 28;
            int sinceLMP = now.difference(healthData.lmpDate!).inDays;
            daysPassed = (sinceLMP % totalDays)+1;
            progress = daysPassed / totalDays;
            break;

          case "pregnant":
            totalDays = 280;
            print("****************************");
            print(healthData.lmpDate);
            final edd = healthData.lmpDate!.add(Duration(days: 280));
            daysPassed = now.difference(healthData.lmpDate!).inDays;
            daysRemaining = edd.difference(now).inDays;
            progress = daysPassed / totalDays;
            break;

          case "withbaby":
            totalDays = 1000;
            daysPassed = now.difference(healthData.lastDeliveryDate!).inDays;
            progress = daysPassed / totalDays;
            break;

          default:
            return renderUserImage(controller.image, null);
        }

        progress = progress.clamp(0.0, 1.0);

        return GestureDetector(
          onTap: () {
            // if(healthData.pregnancyStatus == "pregnant")
            Get.to(()=> HealthMonitoring());
          },
          child: CircularPercentIndicator(
            circularStrokeCap: CircularStrokeCap.round,
            linearGradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                primaryColor.withOpacity(0.8),
                primaryColor,
              ],
            ),
            backgroundColor: accentColor.withOpacity(0.3),
            radius: 80.0,
            lineWidth: 15.0,
            percent: progress,
            center: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "${healthData.pregnancyStatus == "pregnant" ? daysRemaining : daysPassed}".tr,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text("Days ${healthData.pregnancyStatus == "pregnant" ? "to go" : "passed"}".tr),
              ],
            ),
          ),
        );
      },
    ),
  );
}

}

int calcdaysPassed(String dateString) {
  // Parse the date using DateTime's parse method
  DateTime parsedDate = DateTime.parse(dateString);

  // Get the current date
  DateTime currentDate = DateTime.now();

  // Calculate the difference in days
  int daysDifference = currentDate.difference(parsedDate).inDays;

  return daysDifference;
}