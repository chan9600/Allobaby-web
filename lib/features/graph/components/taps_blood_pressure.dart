import 'package:flutter/material.dart';
import 'package:savemom/features/graph/components/bar_chart.dart';

class TapsBloodPressure extends StatelessWidget {
   TapsBloodPressure({super.key, required this.title, required this.data});
  final String title;
  final List data;
  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: ListView(
        children: [
          Column(
            spacing: 20,
            children: [
              Container(
                  padding: EdgeInsets.only(left: 20, top: 20, right: 10),
                  
                  width: double.infinity,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.white,
                      border: Border.all(color: Colors.grey)),
                  child: BarChartGraph(barChartType: BarChartType.type2, data: datas,)),
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white,
                    border: Border.all(color: Colors.grey)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title + " Blood Pressure Summary ",
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    Text(
                        "This week's blood pressure remained within the normal range, averaging 120/78 mmHg. A slight rise was noted on Friday (124/81 mmHg) but returned to normal the next day. The overall trend is stable, with no signs of hypertension.Healthy lifestyle habits appear to be effective. Monitoring should continue daily, and consult a doctor if BP crosses 140/90 mmHg."),
                  ],
                ),
              ),
              Wrap(
                direction: Axis.horizontal,
                spacing: 20,
                runSpacing: 20,
                children: [
                  for (int i = 0; i < data.length; i++)
                    Container(
                      padding: EdgeInsets.all(10),
                      width: 165,
                      height: 90,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.white,
                          border: Border.all(color: Colors.grey)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Sunday, 23 june",
                            style: TextStyle(fontSize: 12),
                          ),
                          Row(
                            spacing: 5,
                            children: [
                              Text(
                                "120/80",
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w700),
                              ),
                              Text(
                                "mmHg",
                                style: TextStyle(fontSize: 15),
                              ),
                            ],
                          ),
                          Container(
                              height: 15,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 2),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: Colors.greenAccent.withOpacity(0.7)),
                              child: Text(
                                "Normal",
                                style: TextStyle(
                                    fontSize: 8, color: Colors.green[800]),
                              ))
                        ],
                      ),
                    ),
                ],
              )
            ],
          ),
        ],
      ),
    );
  }
  List<PressureData> datas = [
  PressureData('Sun', 120, 65),
  PressureData('Mon', 122, 63),
  PressureData('Tue', 118, 70),
  PressureData('Wed', 125, 69),
  PressureData('Thu', 115, 64),
  PressureData('Fri', 110, 67),
  PressureData('Sat', 119, 62),
];
}
