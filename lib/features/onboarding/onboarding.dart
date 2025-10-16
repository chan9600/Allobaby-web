import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/features/main_screen.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  int selectPage = 0;
  PageController controller = PageController();

  @override
  void initState() {
    super.initState();
    controller.addListener(() {
      setState(() {
        selectPage = controller.page?.floor() ?? 0;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color PrimaryColor = Theme.of(context).primaryColor;

    List pageList = [
      {
        "title": "Your Parenting\nJourney, Simplified",
        "subTitle":
            "Support reports, book appointments,\nand manage reminders\nall in one safe place.",
        "image": "assets/General/onboarding_file.png",
      },
      {
        "title": "Here for Every\nMilestone",
        "subTitle":
            "Track your baby's growth, vaccines,\nand health with confidence from\nday one.",
        "image": "assets/General/onboarding_baby.png",
      },
      {
        "title": "Never Miss\nWhat Matters",
        "subTitle":
            "Get instant reminders via WhatsApp,\nSMS, or push notifications tailored\nfor your needs.",
        "image": "assets/General/onboarding_chat.png",
      },
    ];
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
              onPressed: () {Get.offAll(()=> MainScreen());},
              child: Text("Skip",
                  style: TextStyle(fontSize: 16, color: Colors.grey)))
        ],
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          PageView.builder(
            controller: controller,
            itemCount: pageList.length,
            itemBuilder: (context, index) {
              var pageObject = pageList[index] as Map? ?? {};
              return Column(
                children: [
                  SizedBox(height: 20),
                  Container(
                    alignment: Alignment.center,
                    child: Image.asset(
                      pageObject["image"].toString(),
                      width: 215,
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(height: 25),
                  Text(
                    pageObject['title'].toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 20),
                  Text(
                    pageObject['subTitle'].toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                ],
              );
            },
          ),
          Positioned(
            top: 465,
            child: Center(
              child: SmoothPageIndicator(
                  controller: controller,
                  count: 3,
                  effect: ScrollingDotsEffect(
                      spacing: 10,
                      dotWidth: 11,
                      dotHeight: 11,
                      dotColor: PrimaryColor.withOpacity(0.5),
                      fixedCenter: true,
                      activeDotColor: PrimaryColor.withOpacity(0.9))),
            ),
          ),
          Positioned(
              top: 495,
              child: Center(
                  child: ElevatedButton(
                      onPressed: () {
                        if (selectPage >= 2) {
                          Get.offAll(()=> MainScreen());
                        } else {
                          setState(() {
                            selectPage = selectPage + 1;
                          });
                          controller.animateToPage(
                            selectPage,
                            duration: (const Duration(milliseconds: 300)),
                            curve: Curves.linear,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.all(0),
                          shape: RoundedRectangleBorder(),
                          fixedSize: Size(150, 40)),
                      child: Text(
                        "Get Started",
                        style: TextStyle(fontSize: 16),
                      )))),
        ],
      ),
    );
  }
}
