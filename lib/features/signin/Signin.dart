import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:localstorage/localstorage.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/requests/OTPApi.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/config_controller.dart';
import 'package:savemom/features/language/language_search_page.dart';
import 'package:savemom/features/main_screen.dart';
// import 'package:savemom/Config/Colors.dart';
import 'package:savemom/features/signin/controller/signup_controller.dart';
import 'package:savemom/features/signin/register/new_registration.dart';
import 'package:savemom/features/signin/sign_in_courousal.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Signinview extends StatefulWidget {
  const Signinview({super.key});

  @override
  State<Signinview> createState() => _SigninState();
}

class _SigninState extends State<Signinview> {
  final _formKey = GlobalKey<FormState>();
  Signupcontroller signupCont = Get.put(Signupcontroller());
  bool initiate = false;
  bool verified = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> signInWithGoogle() async {
    // Trigger the authentication flow
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

    // Obtain the auth details from the request
    final GoogleSignInAuthentication? googleAuth =
        await googleUser?.authentication;

    print(googleAuth);

    // Create a new credential
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth?.accessToken,
      idToken: googleAuth?.idToken,
    );

    // Once signed in, return the UserCredential
    var d = await FirebaseAuth.instance.signInWithCredential(credential);

    final token = googleAuth?.idToken;

    if (token == null) {
      showToast("Google Auth Failed", false);
    } else {
      final req = await Otpapi.authGoogle(token);

      if (req.success) {
        localStorage.setItem("jwt", req.item["jwt"].toString());
        localStorage.setItem("refresh", req.item["refresh"].toString());
        localStorage.setItem("id", req.id.toString());

        Get.offAll(() => MainScreen());
      } else {
        if (d.user != null) {
          Get.to(() => SetMPIN(
              email: d.user!.email!,
              image: d.user!.photoURL!,
              name: d.user!.displayName!,
              phone: signupCont.phone.text));
        }

        // showToast(req.detail, false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;

    final ConfigController configController = Get.put(ConfigController());

    final Color PrimaryColor = Theme.of(context).primaryColor;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: SizedBox(
          height: Get.height,
          width: Get.width,
          // padding: const EdgeInsets.symmetric(horizontal: 9.0),
          child: Stack(
            children: [
              SizedBox(
                height: Get.height,
                child: width < 600
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: SignInCarousel()),
                          Expanded(
                              flex: 4,
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                
                                  children: [
                                    const SizedBox(height: 8),
                                    const SizedBox(height: 10),
                                    GetBuilder<Signupcontroller>(
                                      init: Signupcontroller(),
                                      builder: (controller) => Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 4.0),
                                              child: Row(
                                                children: [
                                                  Text(
                                                    "Enter Mobile Number".tr,
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Black700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            const SizedBox(height: 10),

                                            Container(
                                              child: Form(
                                                key: _formKey,
                                                child: Stack(
                                                  children: [
                                                    IntlPhoneField(
                                                      controller:
                                                          controller.phone,
                                                      keyboardType:
                                                          TextInputType.phone,

                                                      // countryCodeTextColor:
                                                      // Get.isDarkMode ? White : Black,
                                                      decoration: InputDecoration(
                                                          border:
                                                              UnderlineInputBorder()),
                                                      initialCountryCode: 'IN',
                                                      onCountryChanged:
                                                          (value) {
                                                        controller.countryCode =
                                                            value.dialCode;
                                                      },
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),

                                            const SizedBox(height: 15),

                                            Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: PrimaryColor
                                                        .withOpacity(0.25),
                                                    spreadRadius: 0,
                                                    blurRadius: 15,
                                                    offset: const Offset(0, 5),
                                                  ),
                                                ],
                                              ),
                                              child: Obx(
                                                () => ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    minimumSize: const Size(
                                                        double.infinity, 50),
                                                    elevation: 0,
                                                  ),
                                                  onPressed: controller
                                                          .loading.value
                                                      ? null
                                                      : () async {
                                                          if (int.tryParse(
                                                                      controller
                                                                          .phone
                                                                          .value
                                                                          .text) ==
                                                                  null ||
                                                              int.parse(controller
                                                                      .phone
                                                                      .value
                                                                      .text) <
                                                                  1000000000) {
                                                            Get.snackbar(
                                                              "Invalid Mobile Number"
                                                                  .tr,
                                                              "Please Enter Valid Mobile Number"
                                                                  .tr,
                                                              snackPosition:
                                                                  SnackPosition
                                                                      .BOTTOM,
                                                              backgroundColor:
                                                                  Colors
                                                                      .red[100],
                                                              colorText: Colors
                                                                  .red[900],
                                                              margin:
                                                                  const EdgeInsets
                                                                      .all(16),
                                                              borderRadius: 12,
                                                            );
                                                          } else {
                                                            controller
                                                                .startLoading();

                                                            // final req = await Userapi.checkPhone(controller.phone.text);

                                                            // showToast(req.detail, req.success);

                                                            // if(req.success){

                                                            // }

                                                            await controller
                                                                .sendOtp();

                                                            // else{
                                                            //   Get.toNamed("/register");
                                                            // // await signInWithGoogle();

                                                            // }

                                                            controller
                                                                .stopLoading();
                                                          }
                                                        },
                                                  child: controller
                                                          .loading.value
                                                      ? const SizedBox(
                                                          height: 24,
                                                          width: 24,
                                                          child:
                                                              CircularProgressIndicator(
                                                            color: Colors.white,
                                                            strokeWidth: 2,
                                                          ),
                                                        )
                                                      : Text(
                                                          "GET IN".tr,
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            letterSpacing: 0.8,
                                                          ),
                                                        ),
                                                ),
                                              ),
                                            ),

                                            const SizedBox(height: 15),

                                            // Container(
                                            //   decoration: BoxDecoration(
                                            //     borderRadius: BorderRadius.circular(16),
                                            //     boxShadow: [
                                            //       BoxShadow(
                                            //         color: Colors.grey.withOpacity(0.15),
                                            //         spreadRadius: 0,
                                            //         blurRadius: 10,
                                            //         offset: const Offset(0, 4),
                                            //       ),
                                            //     ],
                                            //   ),
                                            //   child: ElevatedButton.icon(
                                            //     onPressed: () {
                                            //       signInWithGoogle();
                                            //     },
                                            //     icon: Padding(
                                            //       padding: const EdgeInsets.only(right: 8.0),
                                            //       child: CachedNetworkImage(
                                            //         imageUrl:
                                            //         'https://www.google.com/favicon.ico',
                                            //         height: 20,
                                            //         width: 20,
                                            //       ),
                                            //     ),
                                            //     label: Text(
                                            //       "Sign in with Google".tr,
                                            //       style: const TextStyle(
                                            //         color: Colors.black87,
                                            //         fontWeight: FontWeight.w500,
                                            //         fontSize: 15,
                                            //       ),
                                            //     ),
                                            //     style: ElevatedButton.styleFrom(
                                            //       backgroundColor: Colors.white,
                                            //       minimumSize: const Size(double.infinity, 50),
                                            //       shape: RoundedRectangleBorder(
                                            //         borderRadius: BorderRadius.circular(16),
                                            //         side: BorderSide(color: Colors.grey[200]!),
                                            //       ),
                                            //       elevation: 0,
                                            //     ),
                                            //   ),
                                            // ),

                                            // const Spacer(),
                                            SizedBox(
                                              height: 20,
                                            ),

                                            // Terms and Conditions
                                            GetBuilder<ConfigController>(
                                              builder: (controller) =>
                                                  GestureDetector(
                                                onTap: () async {
                                                  _launchURL(controller
                                                      .termslink.value);
                                                },
                                                child: RichText(
                                                  textAlign: TextAlign.center,
                                                  text: TextSpan(
                                                    text:
                                                        'By continuing, You agree that you have read and accept our '
                                                            .tr,
                                                    style: TextStyle(
                                                        color: Colors.grey[600],
                                                        fontSize: 12),
                                                    children: [
                                                      TextSpan(
                                                        text:
                                                            'T&C and Privacy Policy'
                                                                .tr,
                                                        style: TextStyle(
                                                          color: PrimaryColor,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),

                                            const SizedBox(height: 20),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                        ],
                      )
                    : Row(
                   crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 5, child: SignInCarousel()),
                          Expanded(
                              flex: 4,
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const SizedBox(height: 8),
                                    const SizedBox(height: 10),
                                    GetBuilder<Signupcontroller>(
                                      init: Signupcontroller(),
                                      builder: (controller) => Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 4.0),
                                              child: Row(
                                                children: [
                                                  Text(
                                                    "Enter Mobile Number".tr,
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Black700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            const SizedBox(height: 10),

                                            Container(
                                              child: Form(
                                                key: _formKey,
                                                child: Stack(
                                                  children: [
                                                    IntlPhoneField(
                                                      controller:
                                                          controller.phone,
                                                      keyboardType:
                                                          TextInputType.phone,

                                                      // countryCodeTextColor:
                                                      // Get.isDarkMode ? White : Black,
                                                      decoration: InputDecoration(
                                                          border:
                                                              UnderlineInputBorder()),
                                                      initialCountryCode: 'IN',
                                                      onCountryChanged:
                                                          (value) {
                                                        controller.countryCode =
                                                            value.dialCode;
                                                      },
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),

                                            const SizedBox(height: 15),

                                            Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: PrimaryColor
                                                        .withOpacity(0.25),
                                                    spreadRadius: 0,
                                                    blurRadius: 15,
                                                    offset: const Offset(0, 5),
                                                  ),
                                                ],
                                              ),
                                              child: Obx(
                                                () => ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    minimumSize: const Size(
                                                        double.infinity, 50),
                                                    elevation: 0,
                                                  ),
                                                  onPressed: controller
                                                          .loading.value
                                                      ? null
                                                      : () async {
                                                          if (int.tryParse(
                                                                      controller
                                                                          .phone
                                                                          .value
                                                                          .text) ==
                                                                  null ||
                                                              int.parse(controller
                                                                      .phone
                                                                      .value
                                                                      .text) <
                                                                  1000000000) {
                                                            Get.snackbar(
                                                              "Invalid Mobile Number"
                                                                  .tr,
                                                              "Please Enter Valid Mobile Number"
                                                                  .tr,
                                                              snackPosition:
                                                                  SnackPosition
                                                                      .BOTTOM,
                                                              backgroundColor:
                                                                  Colors
                                                                      .red[100],
                                                              colorText: Colors
                                                                  .red[900],
                                                              margin:
                                                                  const EdgeInsets
                                                                      .all(16),
                                                              borderRadius: 12,
                                                            );
                                                          } else {
                                                            controller
                                                                .startLoading();

                                                            // final req = await Userapi.checkPhone(controller.phone.text);

                                                            // showToast(req.detail, req.success);

                                                            // if(req.success){

                                                            // }

                                                            await controller
                                                                .sendOtp();

                                                            // else{
                                                            //   Get.toNamed("/register");
                                                            // // await signInWithGoogle();

                                                            // }

                                                            controller
                                                                .stopLoading();
                                                          }
                                                        },
                                                  child: controller
                                                          .loading.value
                                                      ? const SizedBox(
                                                          height: 24,
                                                          width: 24,
                                                          child:
                                                              CircularProgressIndicator(
                                                            color: Colors.white,
                                                            strokeWidth: 2,
                                                          ),
                                                        )
                                                      : Text(
                                                          "GET IN".tr,
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            letterSpacing: 0.8,
                                                          ),
                                                        ),
                                                ),
                                              ),
                                            ),

                                            const SizedBox(height: 15),

                                            // Container(
                                            //   decoration: BoxDecoration(
                                            //     borderRadius: BorderRadius.circular(16),
                                            //     boxShadow: [
                                            //       BoxShadow(
                                            //         color: Colors.grey.withOpacity(0.15),
                                            //         spreadRadius: 0,
                                            //         blurRadius: 10,
                                            //         offset: const Offset(0, 4),
                                            //       ),
                                            //     ],
                                            //   ),
                                            //   child: ElevatedButton.icon(
                                            //     onPressed: () {
                                            //       signInWithGoogle();
                                            //     },
                                            //     icon: Padding(
                                            //       padding: const EdgeInsets.only(right: 8.0),
                                            //       child: CachedNetworkImage(
                                            //         imageUrl:
                                            //         'https://www.google.com/favicon.ico',
                                            //         height: 20,
                                            //         width: 20,
                                            //       ),
                                            //     ),
                                            //     label: Text(
                                            //       "Sign in with Google".tr,
                                            //       style: const TextStyle(
                                            //         color: Colors.black87,
                                            //         fontWeight: FontWeight.w500,
                                            //         fontSize: 15,
                                            //       ),
                                            //     ),
                                            //     style: ElevatedButton.styleFrom(
                                            //       backgroundColor: Colors.white,
                                            //       minimumSize: const Size(double.infinity, 50),
                                            //       shape: RoundedRectangleBorder(
                                            //         borderRadius: BorderRadius.circular(16),
                                            //         side: BorderSide(color: Colors.grey[200]!),
                                            //       ),
                                            //       elevation: 0,
                                            //     ),
                                            //   ),
                                            // ),

                                            // const Spacer(),
                                            SizedBox(
                                              height: 24,
                                            ),

                                            // Terms and Conditions
                                            GetBuilder<ConfigController>(
                                              builder: (controller) =>
                                                  GestureDetector(
                                                onTap: () async {
                                                  _launchURL(controller
                                                      .termslink.value);
                                                },
                                                child: RichText(
                                                  textAlign: TextAlign.center,
                                                  text: TextSpan(
                                                    text:
                                                        'By continuing, You agree that you have read and accept our '
                                                            .tr,
                                                    style: TextStyle(
                                                        color: Colors.grey[600],
                                                        fontSize: 12),
                                                    children: [
                                                      TextSpan(
                                                        text:
                                                            'T&C and Privacy Policy'
                                                                .tr,
                                                        style: TextStyle(
                                                          color: PrimaryColor,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),

                                            const SizedBox(height: 20),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ))
                        ],
                      ),
              ),
              Positioned(
                  // alignment: Alignment.topRight,
                  top: AppBar().toolbarHeight ?? 10 + 10,
                  right: 10,
                  child: IconButton(
                      onPressed: () {
                        Get.to(() => LanguageSearchPage());
                      },
                      icon: Icon(
                        Icons.translate,
                        color: Colors.white,
                      ))),
            ],
          ),
        ),
      ),
    );
  }

  void _launchURL(String url) async {
    await launchUrl(Uri.parse(url));
  }
}
