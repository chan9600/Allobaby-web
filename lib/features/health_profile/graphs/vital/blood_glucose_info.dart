import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/requests/user/graph_api.dart';
import 'package:savemom/components/skeleton/skeleton_container.dart';
import 'package:savemom/components/skeleton/skeleton_graph.dart';

import 'package:savemom/features/health_profile/graphs/daily_data_graphs.dart';
import 'package:savemom/features/health_profile/graphs/vital/model.dart';
import 'package:savemom/features/user/graph_cards/components/bar_chart_normal.dart';

class BloodGlucoseInfo extends StatefulWidget {
  const BloodGlucoseInfo({super.key});

  @override
  State<BloodGlucoseInfo> createState() => _BloodPressureInfoState();
}

class _BloodPressureInfoState extends State<BloodGlucoseInfo> {
  int selectedIndex = 0;

  bool isLoading = true;

  List<BarChartDataPoint> data = [];

  List<VitalGraphData> history = [];

  String unit = "bpm";

  fetchdata() {
    String mode = selectedIndex == 0 ? "daily" : "monthly";

    GraphApi.getVitalByFilter(Userapi.getUserID()!, mode).then((v) {
      print(v.item);

      final items = VitalGraphData.fromJsonArray(v.items);

      history = items;
      if (v.success) {
        data = items.map((v) {
          return BarChartDataPoint(v.label, v.bloodGlucose.toDouble());
        }).toList();

        setState(() {
          isLoading = false;
        });
      } else {
        // Handle error
        debugPrint("Error fetching vital data: ${v.detail}");
        setState(() {
          isLoading = false;
        });
      }
    }).catchError((error) {
      debugPrint("Error: $error");
      setState(() {
        isLoading = false;
      });
    });
  }

  @override
  void initState() {
    super.initState();

    fetchdata();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    return Scaffold(
      appBar: AppBar(
        title: Text("Blood Glucose".tr),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
        child: Column(
          spacing: 20,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
                padding: EdgeInsets.all(10),
                height: 60,
                width: double.infinity,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white,
                    border: Border.all(color: Colors.grey)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  spacing: 10,
                  children: [
                    for (int i = 0; i < 2; i++)
                      Expanded(
                        child: Container(
                          height: double.infinity,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: selectedIndex == i
                                ? primaryColor.withOpacity(0.3)
                                : Colors.white,
                          ),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                selectedIndex = i;
                              });

                              fetchdata();
                              print(selectedIndex.toString());
                            },
                            highlightColor: primaryColor,
                            borderRadius: BorderRadius.circular(5),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 10,
                              children: [
                                Icon(
                                  i == 0
                                      ? Icons.calendar_month
                                      : i == 1
                                          ? Icons.calendar_today_outlined
                                          : i == 2
                                              ? Icons.calendar_today_rounded
                                              : Icons.calendar_month,
                                  size: 20,
                                  color: selectedIndex == i
                                      ? primaryColor
                                      : Colors.grey[700],
                                ),
                                Text(
                                  i == 0
                                      ? "Daily".tr
                                      : i == 1
                                          ? "Monthly".tr
                                          : i == 2
                                              ? "Year".tr
                                              : "",
                                  style: TextStyle(
                                      color: selectedIndex == i
                                          ? primaryColor
                                          : Colors.grey[700],
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                  ],
                )),
            isLoading
                ? SkeletonGraph()
                : SizedBox(
                    height: 200,
                    width: double.infinity,
                    child: Container(
                      decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: BarChartNormalGraph(
                            data: data,
                            maxY: getMaxY(data) + 2,
                            chartColors: ChartColors.blue,
                          )),
                    ),
                  ),
            Text("History".tr, style: TextStyle(fontSize: 14)),
            Expanded(
              child: isLoading
                  ? SkeletonContainer()
                  : history.isEmpty
                      ? Center(
                          child: Text(
                            "No history data available".tr,
                            style: TextStyle(
                                fontSize: 14, color: Colors.grey[600]),
                          ),
                        )
                      : SingleChildScrollView(
                          child: Wrap(
                            direction: Axis.horizontal,
                            spacing: 20,
                            runSpacing: 20,
                            children: history.map((item) {
                              // Format the date from createdAt
                              String formattedDate = _formatDate(
                                  item.createdAt?.toIso8601String());

                              return Container(
                                padding: EdgeInsets.all(10),
                                width: Get.width / 2.8,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: Colors.white,
                                  border: Border.all(color: Colors.grey),
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      formattedDate,
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    Row(
                                      spacing: 5,
                                      children: [
                                        Text(
                                          "${item.bloodGlucose.toInt()}".tr,
                                          style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700),
                                        ),
                                        Text(
                                          unit.tr,
                                          style: TextStyle(fontSize: 15),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
            )
          ],
        ),
      ),
    );
  }
}

String _formatDate(String? createdAt) {
  if (createdAt == null) return "Unknown date";

  try {
    DateTime dateTime = DateTime.parse(createdAt);
    List<String> weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    List<String> months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];

    String weekday = weekdays[dateTime.weekday - 1];
    String month = months[dateTime.month - 1];

    return "$weekday, ${dateTime.day} $month";
  } catch (e) {
    return "Invalid date";
  }
}

String _getBloodPressureStatus(double systolic, double diastolic) {
  if (systolic < 90 || diastolic < 60) {
    return "Low";
  } else if (systolic < 120 && diastolic < 80) {
    return "Normal";
  } else if (systolic < 130 && diastolic < 80) {
    return "Elevated";
  } else if (systolic < 140 || diastolic < 90) {
    return "High Stage 1";
  } else if (systolic < 180 || diastolic < 120) {
    return "High Stage 2";
  } else {
    return "Crisis";
  }
}

Color _getStatusColor(String status) {
  switch (status) {
    case "Normal":
      return Colors.green;
    case "Low":
      return Colors.blue;
    case "Elevated":
      return Colors.yellow[700]!;
    case "High Stage 1":
    case "High Stage 2":
      return Colors.orange;
    case "Crisis":
      return Colors.red;
    default:
      return Colors.grey;
  }
}
