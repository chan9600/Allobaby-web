import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/api/requests/user/graph_api.dart';

import 'package:savemom/features/graph/components/container.dart';
import 'package:savemom/features/graph/components/linegraph.dart';
import 'package:savemom/features/skeleton/graph.dart';
import 'package:savemom/features/user/graph_cards/components/bar_chart_normal.dart';
import 'package:skeletonizer/skeletonizer.dart';

class StepsGraph extends StatefulWidget {
  final String user_id;
  const StepsGraph({super.key, required this.user_id});

  @override
  State<StepsGraph> createState() => _StepsGraphState();
}

class _StepsGraphState extends State<StepsGraph> {

  bool isLoading = true;

  List<BarChartDataPoint> data = [];

  int max = 0;

  int days = 7;

  int numberofGlassToday = 0;

  DateTime? todayLastRecorded;



  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    final fromDate = now.subtract(Duration(days: now.weekday % 7));
    final toDate = DateTime(now.year, now.month, now.day);

    GraphApi.fetchSleepDuration(widget.user_id, fromDate, toDate).then((response) {
      if (response.success) {
        // Use a logging framework in production instead of print
        debugPrint(response.item.toString());
        final List<dynamic> responseData = response.item["items"];

        List<BarChartDataPoint> formatted = [];

        for (var item in responseData) {
          formatted.add(BarChartDataPoint(item["label"], item['value'].toDouble()));

          if (item['value'] > max) {
            max = item['value'];
          }
        }

        numberofGlassToday = response.item["latest"]["value"] ?? 0;

        setState(() {
          data = formatted;
        });
     
      } else {
        Get.snackbar("Error".tr, (response.detail ?? "An error occurred".tr).toString());
      }
      setState(() {
        isLoading = false;
      });
    }).catchError((error) {
      // Use a logging framework in production instead of print
      debugPrint(error.toString());
      Get.snackbar("Error".tr, "An error occurred while fetching data".tr);
      setState(() {
        isLoading = false;
      });
    });

  }

  



  @override
  Widget build(BuildContext context) {

    if (isLoading) {
      return Skeletonizer(child: skeletonGraph());
    }

    return ContainerWidget(
                    graph: BarChartNormalGraph(data: data,
                    maxY: max.toDouble() + 2, 
                    chartColors: ChartColors.lightPink,
                    ),
                    icon: "assets/graph/graph icon/steps.png",
                    title: "Steps".tr,
                    duration: "This Week",
                    data: "$numberofGlassToday",
                    day: "Stepped",
                    time: "today",
                    health: numberofGlassToday >= 8 ? "Normal" : "Low",
                    onTap: () {},
                    unit: "hours");
  }




}