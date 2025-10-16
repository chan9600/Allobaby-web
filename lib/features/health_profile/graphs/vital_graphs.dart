import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/utils.dart';
import 'package:intl/intl.dart';

import 'package:savemom/api/requests/user/graph_api.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/graph/Blood_pressure.dart';
import 'package:savemom/features/graph/components/bar_chart.dart';
import 'package:savemom/features/graph/components/container.dart';
import 'package:savemom/features/graph/components/linegraph.dart';
import 'package:savemom/features/health_profile/graphs/vital/blood_glucose_info.dart';
import 'package:savemom/features/health_profile/graphs/vital/blood_pressure_info.dart';
import 'package:savemom/features/health_profile/graphs/vital/blood_saturation_info.dart';
import 'package:savemom/features/health_profile/graphs/vital/heart_rate_info.dart';
import 'package:savemom/features/health_profile/graphs/vital/hemoglobin_info.dart';
import 'package:savemom/features/health_profile/graphs/vital/respiratory_rate_info.dart';
import 'package:savemom/features/health_profile/graphs/vital/temperature_info.dart';

import 'package:savemom/features/user/graph_cards/components/line_chart.dart';

import 'package:savemom/model/vital_data.dart';
import 'package:savemom/utils/date_time.dart';
import 'package:skeletonizer/skeletonizer.dart';

class VitalGraphs extends StatefulWidget {
  final String user_id;
  const VitalGraphs({super.key, required this.user_id});

  @override
  State<VitalGraphs> createState() => _VitalGraphsState();
}

class _VitalGraphsState extends State<VitalGraphs> {
  String getTimeLabel(DateTime? date) {
    if (date == null) return "-";
    return DateFormat("dd MMM").format(date);
    //"${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}";
  }

  List<VitalData> vitalDataList = [];

  VitalData latest = VitalData(
    createdAt: DateTime.now(),
    heartRate: 0,
    bloodPressureH: 0,
    bloodPressureL: 0,
  );

  List<PressureData> pressureDataList = [];

  List<LineChartDataPoint> heartRateData = [];
  List<LineChartDataPoint> latestHeartRateData = [];

  List<LineChartDataPoint> bloodGlucose = [];
  List<LineChartDataPoint> latestBloodGlucose = [];

  List<LineChartDataPoint> bloodSaturation = [];
  List<LineChartDataPoint> latestBloodSaturation = [];

  List<LineChartDataPoint> temperature = [];
  List<LineChartDataPoint> latestTemperature = [];

  List<LineChartDataPoint> respiratory = [];
  List<LineChartDataPoint> latestRespiratory = [];

  List<LineChartDataPoint> hemoglobin = [];
  List<LineChartDataPoint> latestHemoglobin = [];

  bool isLoading = true;
  String dayLabel = "";

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    final fromDate = now.subtract(Duration(days: 7));
    final toDate =
        DateTime(now.year, now.month, now.day).add(Duration(days: 1));

    GraphApi.fetchVitals(widget.user_id, fromDate, toDate).then((res) {
      if (res.success) {
        final List<dynamic> responseData = res.items;

        print("Response Data: $responseData");

        vitalDataList = responseData.map((e) => VitalData.fromJson(e)).toList();

        latest = VitalData.fromJson(res.item);

        pressureDataList = vitalDataList.map((e) {
          return PressureData(
            getWeekDayShortName(e.createdAt ?? DateTime.now()),
            e.bloodPressureH.toDouble(),
            e.bloodPressureL.toDouble(),
          );
        }).toList();
        heartRateData = vitalDataList.map((e) {
          return LineChartDataPoint(
              getWeekDayShortName(e.createdAt ?? DateTime.now()),
              e.heartRate.toDouble());
        }).toList();

        latestHeartRateData = heartRateData.length > 7
            ? heartRateData.sublist(heartRateData.length - 7)
            : heartRateData;

        bloodGlucose = vitalDataList.map((e) {
          return LineChartDataPoint(
              getWeekDayShortName(e.createdAt ?? DateTime.now()),
              e.bloodGlucose);
        }).toList();
        latestBloodGlucose = bloodGlucose.length > 7
            ? bloodGlucose.sublist(bloodGlucose.length - 7)
            : bloodGlucose;

        bloodSaturation = vitalDataList.map((e) {
          return LineChartDataPoint(
              getWeekDayShortName(e.createdAt ?? DateTime.now()),
              e.bloodSaturation);
        }).toList();
        latestBloodSaturation = bloodSaturation.length > 7
            ? bloodSaturation.sublist(bloodSaturation.length - 7)
            : bloodSaturation;

        temperature = vitalDataList.map((e) {
          return LineChartDataPoint(
              getWeekDayShortName(e.createdAt ?? DateTime.now()),
              e.temperature);
        }).toList();
        latestTemperature = temperature.length > 7
            ? temperature.sublist(temperature.length - 7)
            : temperature;

        respiratory = vitalDataList.map((e) {
          return LineChartDataPoint(
              getWeekDayShortName(e.createdAt ?? DateTime.now()),
              e.respiratoryRate.toDouble());
        }).toList();
        latestRespiratory = respiratory.length > 7
            ? respiratory.sublist(respiratory.length - 7)
            : respiratory;

        hemoglobin = vitalDataList.map((e) {
          return LineChartDataPoint(
              getWeekDayShortName(e.createdAt ?? DateTime.now()), e.hB);
        }).toList();
        latestHemoglobin = hemoglobin.length > 7
            ? hemoglobin.sublist(hemoglobin.length - 7)
            : hemoglobin;

        setState(() {
          isLoading = false;
        });
      } else {
        // Handle error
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

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final localDate = date.toLocal();
    print("${latest.temperatureUnit} Hai");
    final checkDate = DateTime(localDate.year, localDate.month, localDate.day);

    final difference = checkDate.difference(today).inDays;

    if (difference == 0) {
      return "Today";
    } else if (difference == -1) {
      return "Yesterday";
    } else {
      return "${difference.abs()}d ago";
    }
  }

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    if (isLoading) {
      return Column(
        spacing: 20,
        children: List.generate(
            6,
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
                graph: BarChartGraph(
                  barChartType: BarChartType.type2,
                  chartColors: ChartColors.red,
                  data: pressureDataList,
                ),
                icon: "assets/graph/graph icon/blood pressure.png",
                title: "Blood Pressure".tr,
                duration: "This Week",
                data: latest.bloodPressureH.toString() +
                    "/" +
                    latest.bloodPressureL.toString(),
                day: getDayLabel(latest.createdAt),
                time: getTimeLabel(latest.createdAt),
                health: latest.bloodPressureH < 90 || latest.bloodPressureL < 60
                    ? "Low"
                    : latest.bloodPressureH > 120 || latest.bloodPressureL > 80
                        ? "High"
                        : "Normal",
                onTap: () {
                  Get.to(() => BloodPressureInfo());
                },
                unit: "bp",
              ),
              ContainerWidget(
                graph: LineGraphComponent(data1: latestHeartRateData),
                icon: "assets/graph/graph icon/heart rate.png",
                title: "Heart Rate".tr,
                duration: "This Week",
                data: latest.heartRate.toString(),
                day: getDayLabel(latest.createdAt),
                time: getTimeLabel(latest.createdAt),
                health: latest.heartRate < 60
                    ? "Low"
                    : latest.heartRate > 100
                        ? "High"
                        : "Normal",
                onTap: () {
                  Get.to(() => HeartRateInfo());
                },
                unit: "BPM",
              ),
              ContainerWidget(
                graph: LineGraphComponent(data1: latestBloodGlucose),
                icon: "assets/graph/graph icon/blood glucose.png",
                title: "Blood Glucose".tr,
                duration: "This Week",
                data: "${latest.bloodGlucose.toStringAsFixed(0)}",
                day: getDayLabel(latest.createdAt),
                time: getTimeLabel(latest.createdAt),
                health: latest.bloodGlucose >= 140 ? " High" : "Normal",
                onTap: () {
                  Get.to(() => BloodGlucoseInfo());
                },
                unit: latest.bloodGlucoseUnit,
              ),
              ContainerWidget(
                graph: LineGraphComponent(
                  dotColors: DotColor.red,
                  data1: latestBloodSaturation,
                  graphType: GraphType1.dot,
                ),
                icon: "assets/graph/graph icon/blood saturation.png",
                title: "Blood Saturation".tr,
                duration: "This Week",
                data: "${latest.bloodSaturation.toStringAsFixed(0)}",
                day: getDayLabel(latest.createdAt),
                time: getTimeLabel(latest.createdAt),
                health: latest.bloodSaturation < 95 ? "Low" : "Normal",
                onTap: () {
                  Get.to(() => BloodSaturationInfo());
                },
                unit: "%",
              ),
              ContainerWidget(
                graph: LineGraphComponent(
                  graphType: GraphType1.single,
                  data1: latestTemperature,
                ),
                icon: "assets/graph/graph icon/temperature.png",
                title: "Temperature".tr,
                duration: "This Week",
                data: "${latest.temperature.toStringAsFixed(0)}",
                day: getDayLabel(latest.createdAt),
                time: getTimeLabel(latest.createdAt),
                health: latest.temperature < 38 ? "Normal" : "High",
                onTap: () {
                  Get.to(() => TemperatureInfo());
                },
                unit: "°" + latest.temperatureUnit,
              ),
              ContainerWidget(
                graph: LineGraphComponent(
                  data1: latestRespiratory,
                  graphType: GraphType1.dot,
                  dotColors: DotColor.blue,
                ),
                icon: "assets/graph/graph icon/respiratory rate.png",
                title: "Respiratory Rate".tr,
                duration: "This Week",
                data: "${latest.respiratoryRate.toStringAsFixed(0)}",
                day: getDayLabel(latest.createdAt),
                time: getTimeLabel(latest.createdAt),
                health: latest.respiratoryRate < 12 ? "Low" : "Normal",
                onTap: () {
                  Get.to(() => RespiratoryRateInfo());
                },
                unit: "breaths/min",
              ),
              ContainerWidget(
                graph: LineGraphComponent(
                  data1: latestHemoglobin,
                  graphType: GraphType1.dot,
                  dotColors: DotColor.red,
                ),
                icon: "assets/graph/graph icon/hemoglobin.png",
                title: "Hemoglobin".tr,
                duration: "This Week",
                data: "${latest.hB.toStringAsFixed(0)}",
                day: getDayLabel(latest.createdAt),
                time: getTimeLabel(latest.createdAt),
                health: latest.hB >= 11 ? "Normal" : "Low",
                onTap: () {
                  Get.to(() => HemoglobinInfo());
                },
                unit: "g/dL",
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
                      graph: BarChartGraph(
                        barChartType: BarChartType.type2,
                        chartColors: ChartColors.red,
                        data: pressureDataList,
                      ),
                      icon: "assets/graph/graph icon/blood pressure.png",
                      title: "Blood Pressure".tr,
                      duration: "This Week",
                      data: latest.bloodPressureH.toString() +
                          "/" +
                          latest.bloodPressureL.toString(),
                      day: getDayLabel(latest.createdAt),
                      time: getTimeLabel(latest.createdAt),
                      health: latest.bloodPressureH < 90 ||
                              latest.bloodPressureL < 60
                          ? "Low"
                          : latest.bloodPressureH > 120 ||
                                  latest.bloodPressureL > 80
                              ? "High"
                              : "Normal",
                      onTap: () {
                        final mainController = Get.find<MainController>();
                        final fullView = BloodPressureInfo();
                        mainController.openEndDrawerWith(fullView);
                      },
                      unit: "bp",
                    ),
                  ),
                  Expanded(
                    child: ContainerWidget(
                      graph: LineGraphComponent(data1: latestHeartRateData),
                      icon: "assets/graph/graph icon/heart rate.png",
                      title: "Heart Rate".tr,
                      duration: "This Week",
                      data: latest.heartRate.toString(),
                      day: getDayLabel(latest.createdAt),
                      time: getTimeLabel(latest.createdAt),
                      health: latest.heartRate < 60
                          ? "Low"
                          : latest.heartRate > 100
                              ? "High"
                              : "Normal",
                      onTap: () {
                        final mainController = Get.find<MainController>();
                        final fullView = HeartRateInfo();
                        mainController.openEndDrawerWith(fullView);
                      },
                      unit: "BPM",
                    ),
                  )
                ],
              ),
              Row(
                spacing: 20,
                children: [
                  Expanded(
                    child: ContainerWidget(
                      graph: LineGraphComponent(data1: latestBloodGlucose),
                      icon: "assets/graph/graph icon/blood glucose.png",
                      title: "Blood Glucose".tr,
                      duration: "This Week",
                      data: "${latest.bloodGlucose.toStringAsFixed(0)}",
                      day: getDayLabel(latest.createdAt),
                      time: getTimeLabel(latest.createdAt),
                      health: latest.bloodGlucose >= 140 ? " High" : "Normal",
                      onTap: () {
                        final mainController = Get.find<MainController>();
                        final fullView = BloodGlucoseInfo();
                        mainController.openEndDrawerWith(fullView);
                      },
                      unit: latest.bloodGlucoseUnit,
                    ),
                  ),
                  Expanded(
                    child: ContainerWidget(
                      graph: LineGraphComponent(
                        dotColors: DotColor.red,
                        data1: latestBloodSaturation,
                        graphType: GraphType1.dot,
                      ),
                      icon: "assets/graph/graph icon/blood saturation.png",
                      title: "Blood Saturation".tr,
                      duration: "This Week",
                      data: "${latest.bloodSaturation.toStringAsFixed(0)}",
                      day: getDayLabel(latest.createdAt),
                      time: getTimeLabel(latest.createdAt),
                      health: latest.bloodSaturation < 95 ? "Low" : "Normal",
                      onTap: () {
                        final mainController = Get.find<MainController>();
                        final fullView = BloodSaturationInfo();
                        mainController.openEndDrawerWith(fullView);
                      },
                      unit: "%",
                    ),
                  )
                ],
              ),
              Row(
                spacing: 20,
                children: [
                  Expanded(
                    child: ContainerWidget(
                      graph: LineGraphComponent(
                        graphType: GraphType1.single,
                        data1: latestTemperature,
                      ),
                      icon: "assets/graph/graph icon/temperature.png",
                      title: "Temperature".tr,
                      duration: "This Week",
                      data: "${latest.temperature.toStringAsFixed(0)}",
                      day: getDayLabel(latest.createdAt),
                      time: getTimeLabel(latest.createdAt),
                      health: latest.temperature < 38 ? "Normal" : "High",
                      onTap: () {
                        final mainController = Get.find<MainController>();
                        final fullView = TemperatureInfo();
                        mainController.openEndDrawerWith(fullView);
                      },
                      unit: "°" + latest.temperatureUnit,
                    ),
                  ),
                  Expanded(
                    child: ContainerWidget(
                      graph: LineGraphComponent(
                        data1: latestRespiratory,
                        graphType: GraphType1.dot,
                        dotColors: DotColor.blue,
                      ),
                      icon: "assets/graph/graph icon/respiratory rate.png",
                      title: "Respiratory Rate".tr,
                      duration: "This Week",
                      data: "${latest.respiratoryRate.toStringAsFixed(0)}",
                      day: getDayLabel(latest.createdAt),
                      time: getTimeLabel(latest.createdAt),
                      health: latest.respiratoryRate < 12 ? "Low" : "Normal",
                      onTap: () {
                        final mainController = Get.find<MainController>();
                        final fullView = RespiratoryRateInfo();
                        mainController.openEndDrawerWith(fullView);
                      },
                      unit: "breaths/min",
                    ),
                  )
                ],
              ),
              Row(
                spacing: 20,
                children: [
                  Expanded(
                    child: ContainerWidget(
                      graph: LineGraphComponent(
                        data1: latestHemoglobin,
                        graphType: GraphType1.dot,
                        dotColors: DotColor.red,
                      ),
                      icon: "assets/graph/graph icon/hemoglobin.png",
                      title: "Hemoglobin".tr,
                      duration: "This Week",
                      data: "${latest.hB.toStringAsFixed(0)}",
                      day: getDayLabel(latest.createdAt),
                      time: getTimeLabel(latest.createdAt),
                      health: latest.hB >= 11 ? "Normal" : "Low",
                      onTap: () {
                           final mainController = Get.find<MainController>();
                        final fullView = HemoglobinInfo();
                        mainController.openEndDrawerWith(fullView);
                      },
                      unit: "g/dL",
                    ),
                  ),
                  Expanded(child: SizedBox())
                ],
              )
            ],
          );
  }
}
