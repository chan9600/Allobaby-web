import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/features/signin/controller/signup_controller.dart';
import 'package:savemom/features/signin/signup/Initial/InitialDetails.dart';
import 'package:savemom/utils/pincode.dart';

class AddressDetails extends StatelessWidget {
  final _formKey = GlobalKey<FormState>();

  AddressDetails({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = getPrimaryColor(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: GetBuilder<Signupcontroller>(
              init: Signupcontroller(),
              builder: (controller) => Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Heading
                    Text(
                      "Address Information".tr,
                      style: textTheme.headlineSmall?.copyWith(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 26,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Subheading
                    Text(
                      "Please provide your current address details.".tr,
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[700],
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Door No
                    TextFormField(
                      controller: controller.adline1Controller,
                      decoration: InputDecoration(
                        labelText: "Door No".tr,
                        border: OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter Door No'.tr;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Street Name
                    TextFormField(
                      controller: controller.adline2Controller,
                      decoration: InputDecoration(
                        labelText: "Street Name".tr,
                        border: OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      keyboardType: TextInputType.text,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter Street Name'.tr;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    TextFormField(
                      controller: controller.cityController,
                      decoration: InputDecoration(
                        labelText: "City".tr,
                        border: OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      keyboardType: TextInputType.text,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter City'.tr;
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // Pincode
                    TextFormField(
                      controller: controller.pincodeController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: InputDecoration(
                        labelText: "Pincode".tr,
                        border: OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        counterText: "",
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter Pincode'.tr;
                        }
                        return null;
                      },
                      onChanged: (value) async {
                        if (controller.pincodeController.text.length == 6) {

                          Loadingbar.use("Searching Pincode", ()async{

                          final pincodes = await searchPincode(value);
                          if (pincodes.length >= 2) {
                            controller.adline2Controller.text = pincodes[0];
                            controller.cityController.text = pincodes[1];
                          }

                          });


                        }
                      },
                    ),
                    const SizedBox(height: 32),

                    // Buttons
                    Row(spacing: 10,
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Get.to(() => InitialDetails(), transition: Transition.rightToLeft),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: primaryColor),
                              minimumSize: Size(100, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(32),
                              ),
                            ),
                            child: Text(("Skip".tr).toUpperCase()),
                          ),
                        ),
                        
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                Get.to(() => InitialDetails(), transition: Transition.rightToLeft);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              minimumSize: Size(100, 48),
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
      ),
    );
  }
}
