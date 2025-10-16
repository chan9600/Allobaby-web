import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/features/signin/signup/Initial/family_code_screen.dart';
import 'package:savemom/features/signin/signup/Initial/InitialDetails.dart';

class FamilyCodeQuestionScreen extends StatelessWidget {
  const FamilyCodeQuestionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = getPrimaryColor(context);
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32),
            child: Center(
              child: SizedBox(
                width: width<600?double.infinity:600,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                
                  children: [
                    const SizedBox(height: 32),
                    Text(
                      "Do you have a Family Code?".tr,
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                      
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "A family code lets you join your family group and access shared features.".tr,
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 16,
                      ),
                      
                    ),
                    const SizedBox(height: 40),
                
                    Center(
                      child: Image.asset(
                        'assets/features/family/family_walking.png',scale: 4,
                                        
                      ),
                    ),
                
                    const SizedBox(height: 40),
                
                
                    Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Get.to(() => const FamilyCodeScreen(), transition: Transition.rightToLeft);
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(100, 48),
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(32),
                              ),
                              elevation: 2,
                            ),
                            child: Text(
                              "Yes, I have a code".tr,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () {
                              Get.to(() => InitialDetails(), transition: Transition.rightToLeft);
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(100, 48),
                              foregroundColor: primaryColor,
                              side: BorderSide(color: primaryColor, width: 1.5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(32),
                              ),
                            ),
                            child: Text(
                              "No, I don't have a code".tr,
                              style: TextStyle(color: primaryColor, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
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
