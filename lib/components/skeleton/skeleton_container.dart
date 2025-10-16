import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

class SkeletonContainer extends StatelessWidget {
  const SkeletonContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: SingleChildScrollView(
        child: Wrap(
            direction: Axis.horizontal,
            spacing: 20,
            runSpacing: 20,
            children: [
              for (int i = 0; i < 10; i++)
                Container(
                  padding: EdgeInsets.all(10),
                  width: Get.width / 2.8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white,
                    border: Border.all(color: Colors.grey),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 16,
                    children: [
                      Container(
                        height: 18,
                        width: 120,
                        color: Colors.grey[300],
                      ),
                      Row(
                        spacing: 5,
                        children: [
                          Container(
                            height: 14,
                            width: 60,
                            color: Colors.grey[300],
                          ),
                         Container(
                            height: 14,
                            width: 30,
                            color: Colors.grey[300],
                          ),
                        ],
                      ),
                    ],
                  ),
                )
            ]),
      ),
    );
  }
}
