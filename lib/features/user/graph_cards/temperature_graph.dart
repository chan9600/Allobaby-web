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

class TemperatureGraph extends StatefulWidget {
  final String user_id;
  const TemperatureGraph({super.key, required this.user_id});

  @override
  State<TemperatureGraph> createState() => _TemperatureGraphState();
}

class _TemperatureGraphState extends State<TemperatureGraph> {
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

  final List<LineChartDataPoint> sampleData1 = [
    LineChartDataPoint("Sun", 70),
    LineChartDataPoint("Mon", 72),
    LineChartDataPoint("Tue", 71),
    LineChartDataPoint("Wed", 74),
    LineChartDataPoint("Thu", 73),
    LineChartDataPoint("Fri", 71),
    LineChartDataPoint("Sat", 76),
  ];

  final List<LineChartDataPoint> sampleData2 = [
    LineChartDataPoint("Sun", 65),
    LineChartDataPoint("Mon", 67),
    LineChartDataPoint("Tue", 68),
    LineChartDataPoint("Wed", 70),
    LineChartDataPoint("Thu", 72),
    LineChartDataPoint("Fri", 75),
    LineChartDataPoint("Sat", 78),
  ];

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Skeletonizer(child: skeletonGraph());
    }

    return ContainerWidget(
        graph: LineGraphComponent(
          graphType: GraphType1.double,
          data1: sampleData1,
          data2: sampleData2,
        ),
        icon: "assets/graph/graph icon/temperature.png",
        title: "Temperature".tr,
        duration: "This Week",
        data: "$numberofGlassToday",
        day: "Body Temperature",
        time: "today",
        health: numberofGlassToday >= 8 ? "Normal" : "Low",
        onTap: () {},
        unit: "hours");
  }
}
