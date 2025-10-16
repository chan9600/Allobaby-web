import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/features/signin/controller/signup_controller.dart';
import 'package:savemom/features/signin/signup/Initial/InitialDetails.dart';
import 'package:savemom/features/signin/signup/Initial/PregnancyStatus.dart';
import 'package:savemom/features/signin/signup/Initial/family_code_question.dart';
import 'package:savemom/features/signin/signup/Initial/family_code_screen.dart';

class MomOrDad extends StatefulWidget {
  const MomOrDad({super.key});

  @override
  State<MomOrDad> createState() => _MomOrDadState();
}

class _MomOrDadState extends State<MomOrDad> {
  final Signupcontroller controller = Get.put(Signupcontroller());
  final _formKey = GlobalKey<FormState>();
Widget selectPage=SizedBox();
  @override
  Widget build(BuildContext context) {
    final primaryColor = getPrimaryColor(context);
    final secondaryColor = Colors.grey;
     var width = MediaQuery.of(context).size.width;

    return Scaffold(
      endDrawer: Drawer(shape: RoundedRectangleBorder(),child: selectPage,),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 32),
                  Text(
                    "Are you my mom or dad?".tr,
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  Text(
                    "Please select your role to continue".tr,
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _UserTypeButton(
                        userType: UserType.dad,
                        label: "Dad".tr,
                        imagePath: "assets/General/male.png",
                        primaryColor: primaryColor,
                        secondaryColor: secondaryColor,
                      ),
                      SizedBox(width: 32),
                      _UserTypeButton(
                        userType: UserType.mom,
                        label: "Mom".tr,
                        imagePath: "assets/General/female.png",
                        primaryColor: primaryColor,
                        secondaryColor: secondaryColor,
                      ),
                    ],
                  ),
                  SizedBox(height: 48),
                  Row(spacing: 10,
                    children: [
                      // Expanded(
                      //   child: OutlinedButton(
                      //     onPressed: () {

                      //       controller.userType = UserType.relative;

                      //       Get.to(
                      //         () => FamilyCodeQuestionScreen(),
                      //         transition: Transition.rightToLeft,
                      //       );
                      //     },
                      //     style: OutlinedButton.styleFrom(
                      //       minimumSize: const Size(100, 48),
                      //       foregroundColor: primaryColor,
                      //       side: BorderSide(color: primaryColor, width: 1.5),
                      //       shape: RoundedRectangleBorder(
                      //         borderRadius: BorderRadius.circular(32),
                      //       ),
                      //     ),
                      //     child: Text(
                      //       ("Skip".tr).toUpperCase(),
                      //       style: TextStyle(
                      //         color: primaryColor,
                      //         fontWeight: FontWeight.w600,
                              
                      //       ),
                      //     ),
                      //   ),
                      // ),

                      Spacer(),
                     
                      ElevatedButton(
                        onPressed: () {
                          
                          controller.gender = 
                          controller.userType == UserType.dad 
                          ? "Male" : "Female";

                          if(controller.userType == UserType.mom) {
                            // controller.pregnancyStatus = "Not Pregnant";
                                                      Get.to(
                            () => Pregnancystatus(),
                            transition: Transition.rightToLeft,
                          );

                            return;
                          }

                            Get.to(()=> FamilyCodeQuestionScreen(),
                            transition: Transition.rightToLeft
                            );

                          
                                    

                        },
                        style: ElevatedButton.styleFrom(
                          // minimumSize: const Size(100, 48),
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                          elevation: 2,
                        ),
                        child: Text(
                          ("Continue".tr).toUpperCase(),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UserTypeButton extends StatelessWidget {
  final UserType userType;
  final String label;
  final String imagePath;
  final Color primaryColor;
  final Color secondaryColor;

  const _UserTypeButton({
    required this.userType,
    required this.label,
    required this.imagePath,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<Signupcontroller>(
      builder: (controller) {
        final isSelected = controller.userType == userType;
        return AnimatedContainer(
          duration: Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: isSelected ? primaryColor.withOpacity(0.08) : Colors.grey[100],
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? primaryColor : Colors.transparent,
              width: 2,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.15),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                controller.userType = userType;
                controller.update();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? primaryColor : secondaryColor.withOpacity(0.15),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: primaryColor.withOpacity(0.18),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ]
                            : [],
                      ),
                      padding: EdgeInsets.all(18),
                      child: Image.asset(
                        imagePath,
                        height: 56,
                        width: 56,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      label.tr,
                      style: TextStyle(
                        color: isSelected ? primaryColor : Colors.grey[800],
                        fontSize: 18,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
