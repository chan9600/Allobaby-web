import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/export.dart';

enum GraphType1 { single, double, dot }

enum DotColor { red, blue }

class LineChartDataPoint {
  final String label; // e.g., "Mon", "Tue"
  final double value;

  const LineChartDataPoint(this.label, this.value);
}

class LineGraphComponent extends StatelessWidget {
  final List<LineChartDataPoint> data1;
  final List<LineChartDataPoint>? data2;

  List<LineChartDataPoint> emptyData = [
    LineChartDataPoint("Sun", 0),
    LineChartDataPoint("Mon", 0),
    LineChartDataPoint("Tue", 0),
    LineChartDataPoint("Wed", 0),
    LineChartDataPoint("Thu", 0),
    LineChartDataPoint("Fri", 0),
    LineChartDataPoint("Sat", 0),
  ];

  final GraphType1 graphType;
  final DotColor dotColors;

  LineGraphComponent({
    super.key,
    this.graphType = GraphType1.single,
    this.dotColors = DotColor.red,
    required this.data1,
    this.data2,
  });

  List<FlSpot> get _spots1 => List.generate(
      data1.isEmpty ? emptyData.length : data1.length,
      (i) => FlSpot(i.toDouble() + 1,
          data1.isEmpty ? emptyData[i].value : data1[i].value));

  List<FlSpot> get _spots2 => data2 != null
      ? List.generate(
          data2!.length, (i) => FlSpot(i.toDouble() + 1, data2![i].value))
      : [];
  List<String> get _labels => List.generate(
      data1.isEmpty ? emptyData.length : data1.length,
      (i) => data1.isEmpty ? emptyData[i].label : data1[i].label);
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130,
      width: 230,
      padding: EdgeInsets.only(left: 10, right: 10, top: 10),
      child: Column(
        children: [
          data1.isEmpty 
              ? Text(
                  "Data is Empty".tr,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500,color: Colors.grey),
                )
              : SizedBox(),
          Expanded(
            child: LineChart(LineChartData(
                maxX: 7,
                minY: 0,
                titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                            reservedSize: 50,
                            interval: 1,
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              int index = value.toInt() - 1;
                              if (index < 0 || index >= _labels.length)
                                return const SizedBox();
                              return Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Text(_labels[index],
                                    style: const TextStyle(fontSize: 12)),
                              );
                            })),
                    topTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false))),
                gridData: FlGridData(show: false),
                borderData: FlBorderData(
                    show: data1.isEmpty ? true : false,
                    border: Border(
                        bottom: BorderSide(),
                        left: BorderSide())),
                lineBarsData: graphType == GraphType1.single
                    ? [_firstLine()]
                    : graphType == GraphType1.double
                        ? [_firstLine(), _secondLine()]
                        : graphType == GraphType1.dot
                            ? [_dot()]
                            : [])),
          ),
        ],
      ),
    );
  }

  LineChartBarData _firstLine() {
    return LineChartBarData(
        spots: _spots1,
        color: Colors.red,
        dotData: FlDotData(show: false),
        barWidth: 3,
        belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(colors: [
              Colors.red.withOpacity(0.3),
              Colors.red.withOpacity(0.0)
            ], begin: Alignment.topCenter, end: Alignment.bottomCenter)));
  }

  LineChartBarData _secondLine() {
    return LineChartBarData(
        spots: _spots2,
        color: const Color.fromARGB(255, 74, 13, 240),
        dotData: FlDotData(show: false),
        barWidth: 3,
        belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(colors: [
              Color.fromARGB(255, 74, 13, 240).withOpacity(0.3),
              Color.fromARGB(255, 74, 13, 240).withOpacity(0.0)
            ], begin: Alignment.topCenter, end: Alignment.bottomCenter)));
  }

  LineChartBarData _dot() {
    return LineChartBarData(
      spots: _spots1,
      color: dotColors != DotColor.blue
          ? Colors.red
          : const Color.fromARGB(255, 74, 13, 240),
      dotData: FlDotData(show: true),
      barWidth: 0,
    );
  }
}
