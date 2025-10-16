import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:numberpicker/numberpicker.dart';
import 'package:savemom/features/signin/controller/signup_controller.dart';

class AverageCycleLength extends StatelessWidget {
  const AverageCycleLength({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<Signupcontroller>(
      init: Signupcontroller(),
      builder: (controller) => AlertDialog(
        title: Text("Average Length of Cycles".tr),
        content: Container(
          color: Colors.white,
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  NumberPicker(
                    minValue: 28,
                    maxValue: 44,
                    value: controller.avgLengthOfCycles,
                    onChanged: (value) {
                      controller.avgLengthOfCycles = value;
                      controller.update();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
