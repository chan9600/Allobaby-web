

  import 'package:flutter/material.dart';
import 'package:get/utils.dart';
import 'package:savemom/features/graph/components/container.dart';
import 'package:savemom/features/user/graph_cards/components/bar_chart_normal.dart';

Widget skeletonGraph(){

    return ContainerWidget(
                    graph:  BarChartNormalGraph(data: const [
                      BarChartDataPoint("Sun", 2),
                      BarChartDataPoint("Mon", 3),
                      BarChartDataPoint("Tue", 1.5),
                      BarChartDataPoint("Wed", 2.5),
                      BarChartDataPoint("Thu", 3.5),
                      BarChartDataPoint("Fri", 4),
                      BarChartDataPoint("Sat", 2.8),
                    ],
                    maxY: 5,
                    
                    ),
                    icon: "assets/graph/graph icon/mood.png",
                    title: "Glass of Water",
                    duration: "Last 7 Days",
                    data: "140/120",
                    day: "Today",
                    time: "11:00 AM",
                    health: "Normal",
                    onTap: () {},
                    unit: "m");
  }