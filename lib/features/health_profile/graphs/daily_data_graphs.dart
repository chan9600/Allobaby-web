import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/utils.dart';
import 'package:intl/intl.dart';
import 'package:savemom/api/requests/user/graph_api.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/BottomQuestion.dart';
import 'package:savemom/features/graph/components/container.dart';
import 'package:savemom/features/user/graph_cards/components/bar_chart_normal.dart';
import 'package:savemom/model/daily_activity.dart';
import 'package:savemom/utils/date_time.dart';
import 'package:skeletonizer/skeletonizer.dart';

double getMaxY(List<BarChartDataPoint> data) {
  if (data.isEmpty) return 10;
  return data.map((e) => e.value).reduce((a, b) => a > b ? a : b);
}

class DailyDataGraphs extends StatefulWidget {
  final String user_id;
  const DailyDataGraphs({super.key, required this.user_id});

  @override
  State<DailyDataGraphs> createState() => _VitalGraphsState();
}

class _VitalGraphsState extends State<DailyDataGraphs> {
  List<DailyActivity> dailyDatas = [];

  DailyActivity latest = DailyActivity();

  List<BarChartDataPoint> glassOfWater = [];
  List<BarChartDataPoint> sleep = [];
  List<BarChartDataPoint> exercise = [];
  List<BarChartDataPoint> steps = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    final fromDate = now.subtract(Duration(days: 7));
    final toDate =
        DateTime(now.year, now.month, now.day).add(Duration(days: 1));

    GraphApi.fetchDailyData(widget.user_id, fromDate, toDate).then((res) {
      if (res.success) {
        final List<dynamic> responseData = res.items;
        print(responseData);
        dailyDatas =
            responseData.map((e) => DailyActivity.fromJson(e)).toList();

        latest = DailyActivity.fromJson(res.item);

        glassOfWater = dailyDatas.map((e) {
          return BarChartDataPoint(
              getWeekDayShortName(e.date ?? DateTime.now()),
              e.glassOfWater?.toDouble() ?? 0);
        }).toList();

        sleep = dailyDatas.map((e) {
          return BarChartDataPoint(
              getWeekDayShortName(e.date ?? DateTime.now()),
              e.sleepDuration?.toDouble() ?? 0);
        }).toList();

        exercise = dailyDatas.map((e) {
          return BarChartDataPoint(
              getWeekDayShortName(e.date ?? DateTime.now()),
              (e.exercises?.length ?? 0).toDouble());
        }).toList();

        steps = dailyDatas.map((e) {
          return BarChartDataPoint(
              getWeekDayShortName(e.date ?? DateTime.now()),
              (e.medicine?.length ?? 0).toDouble());
        }).toList();

        setState(() {
          isLoading = false;
        });
      } else {
        debugPrint("Error fetching vital data: ${res.detail}");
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

  String getDayLabel(DateTime? date) {
    if (date == null) {
      return "No Date";
    }

    final now = DateTime.now().toUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    final localDate = date;
    final checkDate =
        DateTime.utc(localDate.year, localDate.month, localDate.day);

    final difference = checkDate.difference(today).inDays;

    if (difference == 0) {
      return "Today";
    } else if (difference == -1) {
      return "Yesterday";
    } else {
      return "${difference.abs()}d ago";
    }
  }

  double getMaxY(List<BarChartDataPoint> data) {
    if (data.isEmpty) return 10;
    return data.map((e) => e.value).reduce((a, b) => a > b ? a : b);
  }

  String getTimeLabel(DateTime? date) {
    if (date == null) return "-";
    return DateFormat("dd MMM").format(date);
  }

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    if (isLoading) {
      return Column(
        spacing: 20,
        children: List.generate(
            4,
            (index) => Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Skeletonizer(
                    enabled: true,
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Icon placeholder
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Content placeholder
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 18,
                                    width: 120,
                                    color: Colors.grey[300],
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    height: 14,
                                    width: 80,
                                    color: Colors.grey[300],
                                  ),
                                  const SizedBox(height: 16),
                                  Container(
                                    height: 80,
                                    width: double.infinity,
                                    color: Colors.grey[300],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Container(
                                        height: 14,
                                        width: 40,
                                        color: Colors.grey[300],
                                      ),
                                      const SizedBox(width: 16),
                                      Container(
                                        height: 14,
                                        width: 40,
                                        color: Colors.grey[300],
                                      ),
                                      const SizedBox(width: 16),
                                      Container(
                                        height: 14,
                                        width: 40,
                                        color: Colors.grey[300],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )),
      );
    }

    return width < 600
        ? Column(
            spacing: 20,
            children: [
              ContainerWidget(
                graph: BarChartNormalGraph(
                  data: glassOfWater,
                  maxY: getMaxY(glassOfWater) + 2,
                  chartColors: ChartColors.blue,
                ),
                icon: "assets/bottomsheet/water/glass-of-water.png",
                title: "Glass of Water".tr,
                duration: "This Week",
                data: "${latest.glassOfWater ?? 0}",
                day: getDayLabel(latest.date),
                time: getTimeLabel(latest.date),
                health: (latest.glassOfWater ?? 0) >= 8 ? "Normal" : "Low",
                onTap: () {
                  showModalBottomSheet(
                      isScrollControlled: true,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(12.0)),
                      ),
                      context: context,
                      builder: (BuildContext context) => SizedBox(
                            height: Get.height / 1.2,
                            child: bottomQuestionSheet(context, 2),
                            // Text("Hi")
                          ));
                },
                unit: "glasses",
              ),
              ContainerWidget(
                graph: BarChartNormalGraph(
                  data: sleep,
                  maxY: getMaxY(sleep) + 2,
                  chartColors: ChartColors.violet,
                ),
                icon: "assets/bottomsheet/sleep.png",
                title: "Sleep Duration".tr,
                duration: "This Week",
                data: "${latest.sleepDuration ?? 0}",
                day: getDayLabel(latest.date),
                time: getTimeLabel(latest.date),
                health: (latest.sleepDuration ?? 0) >= 8 ? "Normal" : "Low",
                onTap: () {
                  showModalBottomSheet(
                      isScrollControlled: true,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(12.0)),
                      ),
                      context: context,
                      builder: (BuildContext context) => SizedBox(
                            height: Get.height / 1.2,
                            child: bottomQuestionSheet(context, 4),
                            // Text("Hi")
                          ));
                },
                unit: "hours",
              ),
              ContainerWidget(
                graph: BarChartNormalGraph(
                  data: exercise,
                  maxY: getMaxY(exercise) + 2,
                  chartColors: ChartColors.green,
                ),
                icon: "assets/graph/graph icon/exercise.png",
                title: "Exercise".tr,
                duration: "This Week",
                data: "${latest.exercises?.length ?? 0}",
                day: getDayLabel(latest.date),
                time: getTimeLabel(latest.date),
                health: (latest.exercises?.length ?? 0) >= 1 ? "Normal" : "Low",
                onTap: () {
                  showModalBottomSheet(
                      isScrollControlled: true,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(12.0)),
                      ),
                      context: context,
                      builder: (BuildContext context) => SizedBox(
                            height: Get.height / 1.2,
                            child: bottomQuestionSheet(context, 1),
                            // Text("Hi")
                          ));
                },
                unit: "Activities",
              ),
              ContainerWidget(
                graph: BarChartNormalGraph(
                  data: steps,
                  maxY: getMaxY(steps) + 2,
                  chartColors: ChartColors.lightPink,
                ),
                icon: "assets/graph/graph icon/medicine.png",
                title: "Medicine".tr,
                duration: "Taken This Week",
                data: "${latest.medicine?.length ?? 0} ",
                day: getDayLabel(latest.date),
                time: getTimeLabel(latest.date),
                health: (latest.medicine?.length ?? 0) >= 5 ? "Normal" : "Low",
                onTap: () {
                  showModalBottomSheet(
                      isScrollControlled: true,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(12.0)),
                      ),
                      context: context,
                      builder: (BuildContext context) => SizedBox(
                            height: Get.height / 1.2,
                            child: bottomQuestionSheet(context, 3),
                            // Text("Hi")
                          ));
                },
                unit: "Units",
              ),
            ],
          )
        : Column(
          spacing: 20,
            children: [
              Row(
                spacing: 20,
                children: [
                  Expanded(
                    child: ContainerWidget(
                      graph: BarChartNormalGraph(
                        data: glassOfWater,
                        maxY: getMaxY(glassOfWater) + 2,
                        chartColors: ChartColors.blue,
                      ),
                      icon: "assets/bottomsheet/water/glass-of-water.png",
                      title: "Glass of Water".tr,
                      duration: "This Week",
                      data: "${latest.glassOfWater ?? 0}",
                      day: getDayLabel(latest.date),
                      time: getTimeLabel(latest.date),
                      health:
                          (latest.glassOfWater ?? 0) >= 8 ? "Normal" : "Low",
                      onTap: () {
                        showModalBottomSheet(
                            isScrollControlled: true,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(12.0)),
                            ),
                            context: context,
                            builder: (BuildContext context) => SizedBox(
                                  height: Get.height / 1.2,
                                  child: bottomQuestionSheet(context, 2),
                                  // Text("Hi")
                                ));
                      },
                      unit: "glasses",
                    ),
                  ),
                  Expanded(
                    child: ContainerWidget(
                      graph: BarChartNormalGraph(
                        data: sleep,
                        maxY: getMaxY(sleep) + 2,
                        chartColors: ChartColors.violet,
                      ),
                      icon: "assets/bottomsheet/sleep.png",
                      title: "Sleep Duration".tr,
                      duration: "This Week",
                      data: "${latest.sleepDuration ?? 0}",
                      day: getDayLabel(latest.date),
                      time: getTimeLabel(latest.date),
                      health:
                          (latest.sleepDuration ?? 0) >= 8 ? "Normal" : "Low",
                      onTap: () {
                        showModalBottomSheet(
                            isScrollControlled: true,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(12.0)),
                            ),
                            context: context,
                            builder: (BuildContext context) => SizedBox(
                                  height: Get.height / 1.2,
                                  child: bottomQuestionSheet(context, 4),
                                  // Text("Hi")
                                ));
                      },
                      unit: "hours",
                    ),
                  )
                ],
              ),
              Row(spacing: 20,
                children: [
                  Expanded(
                    child: ContainerWidget(
                      graph: BarChartNormalGraph(
                        data: exercise,
                        maxY: getMaxY(exercise) + 2,
                        chartColors: ChartColors.green,
                      ),
                      icon: "assets/graph/graph icon/exercise.png",
                      title: "Exercise".tr,
                      duration: "This Week",
                      data: "${latest.exercises?.length ?? 0}",
                      day: getDayLabel(latest.date),
                      time: getTimeLabel(latest.date),
                      health: (latest.exercises?.length ?? 0) >= 1
                          ? "Normal"
                          : "Low",
                      onTap: () {
                        showModalBottomSheet(
                            isScrollControlled: true,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(12.0)),
                            ),
                            context: context,
                            builder: (BuildContext context) => SizedBox(
                                  height: Get.height / 1.2,
                                  child: bottomQuestionSheet(context, 1),
                                  // Text("Hi")
                                ));
                      },
                      unit: "Activities",
                    ),
                  ),
                  Expanded(
                    child: ContainerWidget(
                      graph: BarChartNormalGraph(
                        data: steps,
                        maxY: getMaxY(steps) + 2,
                        chartColors: ChartColors.lightPink,
                      ),
                      icon: "assets/graph/graph icon/medicine.png",
                      title: "Medicine".tr,
                      duration: "Taken This Week",
                      data: "${latest.medicine?.length ?? 0} ",
                      day: getDayLabel(latest.date),
                      time: getTimeLabel(latest.date),
                      health: (latest.medicine?.length ?? 0) >= 5
                          ? "Normal"
                          : "Low",
                      onTap: () {
                        showModalBottomSheet(
                            isScrollControlled: true,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(12.0)),
                            ),
                            context: context,
                            builder: (BuildContext context) => SizedBox(
                                  height: Get.height / 1.2,
                                  child: bottomQuestionSheet(context, 3),
                                  // Text("Hi")
                                ));
                      },
                      unit: "Units",
                    ),
                  )
                ],
              )
            ],
          );
  }
}
