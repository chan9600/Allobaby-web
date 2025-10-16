import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/api/requests/user/graph_api.dart';

import 'package:savemom/features/graph/components/container.dart';
import 'package:savemom/features/graph/components/linegraph.dart';
import 'package:savemom/features/skeleton/graph.dart';
import 'package:savemom/features/user/graph_cards/components/bar_chart_normal.dart';
import 'package:savemom/features/user/graph_cards/components/line_chart.dart';
import 'package:skeletonizer/skeletonizer.dart';

class BloodSaturationGraph extends StatefulWidget {
  final String user_id;
  const BloodSaturationGraph({super.key, required this.user_id});

  @override
  State<BloodSaturationGraph> createState() => _BloodSaturationGraphState();
}

class _BloodSaturationGraphState extends State<BloodSaturationGraph> {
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

    GraphApi.fetchSleepDuration(widget.user_id, fromDate, toDate)
        .then((response) {
      if (response.success) {
        // Use a logging framework in production instead of print
        debugPrint(response.item.toString());
        final List<dynamic> responseData = response.item["items"];

        List<BarChartDataPoint> formatted = [];

        for (var item in responseData) {
          formatted
              .add(BarChartDataPoint(item["label"], item['value'].toDouble()));

          if (item['value'] > max) {
            max = item['value'];
          }
        }

        numberofGlassToday = response.item["latest"]["value"] ?? 0;

        setState(() {
          data = formatted;
        });
      } else {
        Get.snackbar(
            "Error".tr, (response.detail ?? "An error occurred".tr).toString());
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

  List<LineChartDataPoint> sampleData1 = [
    LineChartDataPoint("Sun", 70),
    LineChartDataPoint("Mon", 72),
    LineChartDataPoint("Tue", 71),
    LineChartDataPoint("Wed", 74),
    LineChartDataPoint("Thu", 73),
    LineChartDataPoint("Fri", 71),
    LineChartDataPoint("Sat", 76),
  ];

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Skeletonizer(child: skeletonGraph());
    }

    return ContainerWidget(
        graph: LineGraphComponent(
          dotColors: DotColor.red,
          data1: sampleData1,
          graphType: GraphType1.dot,
        ),
        icon: "assets/graph/graph icon/blood saturation.png",
        title: "Blood Saturation".tr,
        duration: "This Week".tr,
        data: "$numberofGlassToday",
        day: "Oxygen Level".tr,
        time: "today".tr,
        health: numberofGlassToday >= 8 ? "Normal" : "Low",
        onTap: () {},
        unit: "hours".tr);
  }
}
