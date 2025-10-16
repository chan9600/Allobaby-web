import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';

class BarChartDataPoint {
  final String label;
  final double value;

  const BarChartDataPoint(this.label, this.value);
}

enum BarChartType { type1, type2 }

enum ChartColors {
  red,
  green,
  blue,
  pink,
  violet,
  lightPink,
}

class BarChartNormalGraph extends StatelessWidget {
  BarChartNormalGraph({
    super.key,
    required this.data,
    this.barChartType = BarChartType.type1,
    this.chartColors = ChartColors.lightPink,
    this.maxY = 120,
    this.minY = 0,
  });

  final List<BarChartDataPoint> data;
  final BarChartType barChartType;
  final ChartColors chartColors;
  final double maxY;
  final double minY;

  List<BarChartDataPoint> emptyData = [
    BarChartDataPoint("Sun", 0),
    BarChartDataPoint("Mon", 0),
    BarChartDataPoint("Tue", 0),
    BarChartDataPoint("Wed", 0),
    BarChartDataPoint("Thu", 0),
    BarChartDataPoint("Fri", 0),
    BarChartDataPoint("Sat", 0),
  ];

  @override
  Widget build(BuildContext context) {
    List currentData = data.length > 7 ? data.sublist(data.length - 7) : data;

    final ThemeData theme = Theme.of(context);
    final Color primaryColor = theme.primaryColor;
    return Padding(
      padding: EdgeInsets.only(left: data.isEmpty ? 8.0 : 0),
      child: SizedBox(
        height: 130,
        width: 230,
        child: Column(
          children: [
            data.isEmpty
                ? Text(
                    "Data is Empty".tr,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500,color: Colors.grey),
                  )
                : SizedBox(),
            Expanded(
              child: BarChart(
                BarChartData(
                  borderData: FlBorderData(
                      show: data.isEmpty ? true : false,
                      border: Border(
                          bottom: BorderSide(),
                          left: BorderSide())),
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY,
                  minY: minY,
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: false,
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        reservedSize: 50,
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          int idx = value.toInt();
                          if (idx < 0 || data.isEmpty
                              ? idx >= emptyData.length
                              : idx >= currentData.length)
                            return const SizedBox();
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(
                              data.isEmpty
                                  ? emptyData[idx].label
                                  : currentData[idx].label,
                              style: const TextStyle(fontSize: 12),
                            ),
                          );
                        },
                      ),
                    ),
                    rightTitles: AxisTitles(
                        sideTitles: SideTitles(
                            showTitles: barChartType == BarChartType.type1
                                ? false
                                : true,
                            interval: 30,
                            reservedSize: 40)),
                    topTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: barChartType == BarChartType.type1 ? false : true,
                    horizontalInterval: 30,
                    verticalInterval: 30,
                    drawVerticalLine: false,
                  ),
                  barGroups: data.isEmpty
                      ? emptyData
                          .asMap()
                          .map((i, item) => MapEntry(
                                i,
                                BarChartGroupData(
                                  x: i,
                                  barRods: [
                                    BarChartRodData(
                                      fromY: 0,
                                      toY: item.value,
                                      width: 12,
                                      color: chartColors ==
                                              ChartColors.lightPink
                                          ? primaryColor.withOpacity(0.3)
                                          : chartColors == ChartColors.red
                                              ? primaryColor
                                              : chartColors == ChartColors.green
                                                  ? Colors.greenAccent
                                                  : chartColors ==
                                                          ChartColors.blue
                                                      ? Colors.blue
                                                      : chartColors ==
                                                              ChartColors.pink
                                                          ? primaryColor
                                                              .withOpacity(0.7)
                                                          : chartColors ==
                                                                  ChartColors
                                                                      .violet
                                                              ? Colors.blue[900]
                                                              : Colors
                                                                  .transparent,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ],
                                ),
                              ))
                          .values
                          .toList()
                      : currentData
                          .asMap()
                          .map((i, item) => MapEntry(
                                i,
                                BarChartGroupData(
                                  x: i,
                                  barRods: [
                                    BarChartRodData(
                                      fromY: 0,
                                      toY: item.value,
                                      width: 12,
                                      color: chartColors ==
                                              ChartColors.lightPink
                                          ? primaryColor.withOpacity(0.3)
                                          : chartColors == ChartColors.red
                                              ? primaryColor
                                              : chartColors == ChartColors.green
                                                  ? Colors.greenAccent
                                                  : chartColors ==
                                                          ChartColors.blue
                                                      ? Colors.blue
                                                      : chartColors ==
                                                              ChartColors.pink
                                                          ? primaryColor
                                                              .withOpacity(0.7)
                                                          : chartColors ==
                                                                  ChartColors
                                                                      .violet
                                                              ? Colors.blue[900]
                                                              : Colors
                                                                  .transparent,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ],
                                ),
                              ))
                          .values
                          .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
