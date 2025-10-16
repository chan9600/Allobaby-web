import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/export.dart';
import 'package:savemom/features/graph/components/bar_chart.dart';
import 'package:savemom/features/graph/components/container.dart';
import 'package:savemom/features/graph/components/linegraph.dart';

// ignore: must_be_immutable
class Allowear extends StatelessWidget {
  Allowear({super.key});

  final List icon = [
    {"icon": "assets/graph/Frame.png", "title": "Bluetooth"},
    {"icon": "assets/graph/Vector.png", "title": "Blink"},
    {"icon": "assets/graph/Frame (1).png", "title": "Sync Data"},
    {"icon": "assets/graph/Frame (2).png", "title": "Battery"}
  ];

  final List graphIcon = [
  {"icon": "assets/graph/graph icon/sleep.png", "title": "Sleep"},
    {"icon": "assets/graph/graph icon/steps.png", "title": "Steps"},
    {"icon": "assets/graph/graph icon/blood pressure.png", "title": "Blood Pressure"},
    {"icon": "assets/graph/graph icon/heart rate.png", "title": "Heart Rate"},
    {"icon": "assets/graph/graph icon/blood saturation.png", "title": "Blood Saturation"},
    {"icon": "assets/graph/graph icon/temperature.png", "title": "Temperature"},
    {"icon": "assets/graph/graph icon/blood glucose.png", "title": "Blood Glucose"},
    {"icon": "assets/graph/graph icon/respiratory rate.png", "title": "Respiratory Rate"},
    {"icon": "assets/graph/graph icon/hemoglobin.png", "title": "Hemoglobin"}
  ];
  List graph = [
    LineGraph(
      graphType: GraphType.single,
    ),
    LineGraph(
      graphType: GraphType.single,
    ),
    BarChartGraph(
      barChartType: BarChartType.type2, data: [],
    ),
    LineGraph(
      graphType: GraphType.single,
    ),
    LineGraph(
      graphType: GraphType.dot,
      dotColors: DotColors.blue,
    ),
    LineGraph(
      graphType: GraphType.dot,
      dotColors: DotColors.red,
    ),
    LineGraph(
      graphType: GraphType.double,
    ),
    LineGraph(
      graphType: GraphType.dot,
      dotColors: DotColors.blue,
    ),
    LineGraph(
      graphType: GraphType.dot,
      dotColors: DotColors.red,
    ),
  ];
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color primaryColor = theme.primaryColor;
    return Scaffold(
      appBar: AppBar(
        title: Text("Allowear".tr),

      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: SizedBox(
            child: Column(
              spacing: 20,
              children: [
                Center(
                  child: SizedBox(
                    child: Stack(
                      children: [
                        Image.asset("assets/graph/Group 1000004422.png"),
                        Positioned(
                            top: 65,
                            left: 65,
                            child: Image.asset(
                                "assets/graph/Simplification (2).png")),
                      ],
                    ),
                  ),
                ),
                Column(
                  spacing: 25,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        for (int i = 0; i < 3; i++)
                          Column(
                            children: [
                              Text(
                                "1841".tr,
                                style: TextStyle(
                                    fontSize: 22, fontWeight: FontWeight.w700),
                              ),
                              Text("Steps".tr, style: TextStyle(fontSize: 17))
                            ],
                          )
                      ],
                    ),
                    Divider(
                      color: Colors.grey,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        for (int i = 0; i < 4; i++)
                          Column(
                            spacing: 10,
                            children: [
                              Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                    color: primaryColor.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(50)),
                                child: InkWell(
                                    onTap: () {},
                                    borderRadius: BorderRadius.circular(50),
                                    highlightColor: primaryColor,
                                    child: Image.asset(icon[i]["icon"])),
                              ),
                              Text(
                                "${icon[i]["title"]}".tr,
                                style: TextStyle(fontSize: 14),
                              )
                            ],
                          ),
                      ],
                    ),
                    Divider(
                      color: Colors.grey,
                    ),
                  ],
                ),
                Column(
                  spacing: 20,
                  children: [
                    for (int i = 0; i < 9; i++)
                      ContainerWidget(
                        icon: graphIcon[i]["icon"],
                        title: graphIcon[i]["title"],
                        duration: "Last 7 Days",
                        data: "140/120",
                        day: "Today",
                        time: "11:00 AM",
                        health: "Normal",
                        onTap: () {},
                        unit: "m",
                        graph: graph[i],
                      )
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
