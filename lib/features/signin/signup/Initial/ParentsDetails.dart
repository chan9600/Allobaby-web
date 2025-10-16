import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/features/signin/controller/signup_controller.dart';
import 'package:savemom/features/signin/signup/Initial/LastCycleUI.dart';

// ignore: must_be_immutable
class ParentDetails extends StatelessWidget {
  ParentDetails({super.key});

  final Signupcontroller controller = Get.put(Signupcontroller());
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final primaryColor = Get.theme.primaryColor;

    return Container(
      color: Colors.white,
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 32),
                  // Heading
                  Text(
                    "Partner Details".tr,
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Subheading
                  FittedBox(
                    child: Text(
                      "Please enter your partner's name and mobile number".tr,
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: controller.partnerNameController,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter Partner Name'.tr;
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            labelText: "Partner Name".tr,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: controller.partnerMobileNumber,
                          validator: (value) {
                            if (value == null || value.isEmpty || value.length < 10) {
                              return 'Please enter Partner Mobile Number'.tr;
                            }
                            return null;
                          },
                          maxLength: 10,
                          decoration: InputDecoration(
                            labelText: "Partner Mobile Number".tr,
                            border: const OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Spacer(),
                     Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              Get.to(() => LastCycleUI(),
                                  transition: Transition.rightToLeft);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(100, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(32),
                            ),
                          ),
                          child: Text(("Continue".tr).toUpperCase()),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

}
