import 'package:flutter/material.dart';

import 'package:savemom/features/graph/components/taps_blood_pressure.dart';

class PressureGraph extends StatefulWidget {
  PressureGraph({super.key});

  @override
  State<PressureGraph> createState() => _PressureGraphState();
}

int selectedIndex = 1;

List taps = [
  TapsBloodPressure(data: ["1","2","3","4","5","6","7"],title: "Weekly",),
  TapsBloodPressure(data: ["1","2"],title: "Monthly",),
  TapsBloodPressure(data: ["1","2"],title: "Yearly",),
];

class _PressureGraphState extends State<PressureGraph> {
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color primaryColor = theme.primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: Text("Blood Pressure"),
        elevation: 5,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
        child: Column(
          spacing: 20,
          children: [
            Container(
                padding: EdgeInsets.all(10),
                height: 55,
                width: double.infinity,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white,
                    border: Border.all(color: Colors.grey)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  spacing: 10,
                  children: [
                    for (int i = 0; i < 3; i++)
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
                                      ? "Week"
                                      : i == 1
                                          ? "Month"
                                          : i == 2
                                              ? "Year"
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
            taps[selectedIndex]
          ],
        ),
      ),
    );
  }
}
