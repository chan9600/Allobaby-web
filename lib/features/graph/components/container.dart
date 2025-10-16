import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/export.dart';

class ContainerWidget extends StatelessWidget {
  const ContainerWidget(
      {super.key,
      required this.icon,
      required this.title,
      required this.duration,
      required this.data,
      required this.day,
      required this.time,
      required this.health,
      required this.onTap,
      required this.unit,
      required this.graph});
  final String icon;
  final String title;
  final String duration;
  final String data;
  final String unit;
  final String day;
  final String time;
  final String health;
  final VoidCallback onTap;
  final Widget graph;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:onTap,
      child: Container(
        height: 220,
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
            border: Border.all(color: Colors.grey)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              children: [
                Row(
                  children: [
                    Row(
                      spacing: 15,
                      children: [
                        Image.asset(
                          icon,
                          height: 30,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title.tr,
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            Text(duration.tr)
                          ],
                        )
                      ],
                    ),
                    Spacer(),
                    Container(
                      width: 25,
                      height: 25,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Colors.grey[300],
                      ),
                      child: Icon(
                        Icons.remove_red_eye,
                        size: 20,
                        color: Colors.blueGrey,
                      ),
                    )
                  ],
                ),
              ],
            ),
            Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 115,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        spacing: 5,
                        children: [
                          Row(
                            spacing: 5,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                data.tr,
                                style: TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.w700),
                              ),
                              Text(
                                unit.tr,
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w500),
                              )
                            ],
                          ),
                          SizedBox(
                            width: 110,
                            child: AutoSizeText(
                              "$day, ".tr + "$time",
                              maxFontSize: 12,
                              maxLines: 1,
                            ),
                          ),
                          Container(
                              height: 15,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 2),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: Colors.greenAccent.withOpacity(0.7)),
                              child: Text(
                                health.tr,
                                style: TextStyle(
                                    fontSize: 8, color: Colors.green[800]),
                              )),
                          SizedBox(
                            height: 20,
                          )
                        ],
                      ),
                    ),
                    Expanded(child: graph)
                  ],
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
