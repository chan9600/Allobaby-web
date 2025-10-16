import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

enum GraphType { single, double, dot }

enum DotColors { red, blue }


  const List<FlSpot> ddata1 = [
    FlSpot(1, 3),
    FlSpot(2, 4),
    FlSpot(3, 6),
    FlSpot(4, 6),
    FlSpot(5, 7),
    FlSpot(6, 8),
    FlSpot(7, 9),
  ];
  const List<FlSpot> ddata2 = [
    FlSpot(1, 5),
    FlSpot(2, 7),
    FlSpot(3, 9),
    FlSpot(4, 11),
    FlSpot(5, 13),
    FlSpot(6, 15),
    FlSpot(7, 17),
  ];

class LineGraph extends StatelessWidget {

  final List<FlSpot> data3 = [
    FlSpot(1, 5),
    FlSpot(2, 7),
    FlSpot(3, 9),
    FlSpot(4, 11),
    FlSpot(5, 13),
    FlSpot(6, 15),
    FlSpot(7, 17),
  ];

  final List day = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];

  final GraphType graphType;
  final DotColors dotColors;

  final List<FlSpot> data;
  final List<FlSpot> data2;

  LineGraph({
    super.key,
    this.graphType = GraphType.single,
    this.dotColors = DotColors.red,
    this.data = ddata1,
    this.data2 = ddata2,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 130,
          width: 230,
          child: Padding(
            padding: const EdgeInsets.only(left: 20, bottom: 20),
            child: LineChart(LineChartData(
                maxX: 7,
                titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                      reservedSize: 15,
                      interval: 1,
                      showTitles: true,
                      getTitlesWidget: (value, meta) => Text(
                        "${day[(value - 1).toInt()]}",
                        style: TextStyle(fontSize: 12),
                      ),
                    )),
                    topTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false))),
                gridData: FlGridData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: graphType == GraphType.single
                    ? [_firstLine(data)]
                    : graphType == GraphType.double
                        ? [_firstLine(data2), _secondLine(data2)]
                        : graphType == GraphType.dot
                            ? [_dot(data)]
                            : [])),
          ),
        )
      ],
    );
  }

  LineChartBarData _firstLine(data) {
    return LineChartBarData(
        spots: data,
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

  LineChartBarData _secondLine(data) {
    return LineChartBarData(
        spots: data,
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

  LineChartBarData _dot(data) {
    return LineChartBarData(
      spots: data,
      color: dotColors != DotColors.blue
          ? Colors.red
          : const Color.fromARGB(255, 74, 13, 240),
      dotData: FlDotData(show: true),
      barWidth: 0,
    );
  }
}
