import 'package:flutter/material.dart';
import 'package:savemom/features/graph/components/bar_chart.dart';
import 'package:savemom/features/graph/components/container.dart';
import 'package:savemom/features/graph/components/linegraph.dart';

// ignore: must_be_immutable
class HealthDetails extends StatelessWidget {
  HealthDetails({super.key});
  final List graphIcon = [
    {"icon": "assets/graph/graph icon/mood.png", "title": "Mood"},
    {"icon": "assets/graph/graph icon/exercise.png", "title": "Exercise"},
    {
      "icon": "assets/graph/graph icon/glass of water.png",
      "title": "Glass of Water.png"
    },
    {"icon": "assets/graph/graph icon/medicine.png", "title": "Medicine"},
    {"icon": "assets/graph/graph icon/sleep.png", "title": "Sleep"},
    {"icon": "assets/graph/graph icon/steps.png", "title": "Steps"},
    {
      "icon": "assets/graph/graph icon/blood pressure.png",
      "title": "Blood Pressure"
    },
    {"icon": "assets/graph/graph icon/heart rate.png", "title": "Heart Rate"},
    {
      "icon": "assets/graph/graph icon/blood saturation.png",
      "title": "Blood Saturation"
    },
    {"icon": "assets/graph/graph icon/temperature.png", "title": "Temperature"},
    {
      "icon": "assets/graph/graph icon/blood glucose.png",
      "title": "Blood Glucose"
    },
    {
      "icon": "assets/graph/graph icon/respiratory rate.png",
      "title": "Respiratory Rate"
    },
    {"icon": "assets/graph/graph icon/hemoglobin.png", "title": "Hemoglobin"}
  ];

  List graph = [
    BarChartGraph(
      chartColors: ChartColors.red, data: [],
    ),
    BarChartGraph(
      chartColors: ChartColors.green, data: [],
    ),
    BarChartGraph(
      chartColors: ChartColors.blue, data: [],
    ),
    BarChartGraph(
      chartColors: ChartColors.pink, data: [],
    ),
    BarChartGraph(
      chartColors: ChartColors.violet, data: [],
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
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color primaryColor = theme.primaryColor;
    return Scaffold(
      appBar: AppBar(
        title: Text("Health Details"),
        elevation: 5,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            spacing: 20,
            children: [
              Row(
                children: [
                  Spacer(),
                  Row(
                    spacing: 12,
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        color: primaryColor,
                        size: 20,
                      ),
                      Text(
                        "09/07/2025",
                        style: TextStyle(fontSize: 15),
                      )
                    ],
                  )
                ],
              ),
              Column(
                spacing: 10,
                children: [
                  SizedBox(
                      width: 180,
                      child: Image.asset(
                        "assets/bottomsheet/water/baby.png",
                      )),
                  Text(
                    "35 Weeks, 5 days",
                    style: TextStyle(
                        fontSize: 20,
                        color: primaryColor,
                        fontWeight: FontWeight.w600),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Container(
                      padding: EdgeInsets.all(10),
                      height: 180,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.white,
                          border: Border.all(color: Colors.grey)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (int i = 0; i < 3; i++)
                            Column(
                              spacing: 20,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.keyboard_double_arrow_right_sharp,
                                  color: primaryColor,
                                  size: 28,
                                ),
                                Text(
                                  "158",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  "Pday",
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey),
                                )
                              ],
                            )
                        ],
                      )),
                
                
                ],
              ),
              for (int i = 0; i < 13; i++)
                ContainerWidget(
                    graph: graph[i],
                    icon: graphIcon[i]["icon"],
                    title: graphIcon[i]["title"],
                    duration: "Last 7 Days",
                    data: "140/120",
                    day: "Today",
                    time: "11:00 AM",
                    health: "Normal",
                    onTap: () {},
                    unit: "m")
            ],
          ),
        ),
      ),
    );
  }
}
