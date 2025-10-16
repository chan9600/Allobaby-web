import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:localstorage/localstorage.dart';
import 'package:savemom/api/requests/OTPApi.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/features/main_screen.dart';
import 'package:savemom/features/onboarding/onboarding.dart';
import 'package:savemom/features/signin/otp_verification.dart';
import 'package:savemom/features/signin/signup/Initial/MomOrDad.dart';

class Signupcontroller extends GetxController{

  bool online = false;
  RxString greeting = "" .obs;

  TextEditingController phone = TextEditingController();
  String countryCode = "91";

      RxBool loading = false.obs;

      String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return "Good Morning";
    } else if (hour < 18 || hour == 12) {
      return "Good Afternoon";
    } else {
      return "Good Evening";
    }
  }
   void updateGreeting() {
      greeting.value = getGreeting();
  }

    final familyCodeController = TextEditingController();
  String? familyId;

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    
      updateGreeting();
    Timer.periodic(const Duration(minutes: 1), (timer) {
      updateGreeting();
    });
  }

    startLoading(){
      loading = true.obs;
      update();
    }

     stopLoading(){
      loading = false.obs;
      update();
    }

    TextEditingController otp = TextEditingController();

    dynamic oid;


    Future<void> sendOtp() async {

  var r = await Otpapi.sendOtp(phone.text, countryCode);
  otp.text = "";

  if(r.success){
    oid=r.id;
    Get.to(()=>Otpverification());
  }else{
    showToast(r.detail,false);
  }


}


Future<void> verifyOtp() async {


var res = await Otpapi.verifyOTP(otp.text,oid);

  print(res.success);
  print(res.detail);
  


  if(res.success){

      if(res.id !=null){

    localStorage.setItem("jwt", res.item["jwt"].toString());
    localStorage.setItem("refresh", res.item["refresh"].toString());
    localStorage.setItem("id", res.id.toString());


    Get.offAll(()=> Onboarding());


    // showToast("Login Successful".tr, true);


  }else{




    Get.snackbar("No User Found".tr, "Please create new account.".tr,
    snackPosition: SnackPosition.BOTTOM
    );

    Get.to(()=>MomOrDad(), transition: Transition.rightToLeft, duration: const Duration(milliseconds: 500));


  }


  }else{

    showToast(res.detail, false);


  }









return;
// if(otp.text=="999777"){
//   await checkUser();
//   return;
// }

// if(res){
//   await checkUser();
// }else{
//   Get.snackbar("Invalid OTP", "Please Enter Correct OTP",snackPosition: SnackPosition.BOTTOM);
// }
}



// signup up

  List<String> pregnancyStatusList = ["notpregnant","pregnant","withbaby"];
  String pregnancyStatus = "notpregnant";

  // final avgLengthOfCycles = TextEditingController();
  int avgLengthOfCycles = 28;


  String? image;
  String? gender;

  String? bloodGroup;


  UserType userType = UserType.none;
  


  final nameController = TextEditingController();

  final emailController = TextEditingController();

  final ageController = TextEditingController();


  TextEditingController lmpDate = TextEditingController();
  TextEditingController edDate = TextEditingController();
  TextEditingController dateofdelivery= TextEditingController();
  DateTime? lmpDateTime;
  DateTime? edDateTime;
  DateTime? dateOfDeliveryTime;

    final adline1Controller = TextEditingController(); // Door No
  final adline2Controller = TextEditingController(); // Street Name
  final cityController = TextEditingController();
  final pincodeController = TextEditingController();



  final partnerNameController = TextEditingController();
  final partnerMobileNumber = TextEditingController();

   getRegisterData() {
    return {
      "name": nameController.text,
      "email": emailController.text,
      "age": ageController.text,
      "dob": DateTime.now().subtract(Duration(days: int.parse(ageController.text) * 365)).toIso8601String(),
      "lmpDate": lmpDateTime?.toIso8601String(),
      "edDate": edDateTime?.toIso8601String(),
      "lastDeliveryDate": dateOfDeliveryTime?.toIso8601String(),
      "adline1": adline1Controller.text,
      "adline2": adline2Controller.text,
      "city": cityController.text,
      "pincode": pincodeController.text,
      "pregnancyStatus": pregnancyStatus,
      "avgLengthOfCycles": avgLengthOfCycles,
      "image": image,
      "gender": gender?.toLowerCase(),
      "bloodGroup": bloodGroup,
      "countryCode": countryCode,
      "phone": phone.text,
      "userType": userType.toString().split('.').last,
      "familyID" : familyId

    };
  }

  Future<void> createUser() async {
    final data = getRegisterData();

    final req = await Userapi.registerUser(data);

    if(req.success){
      localStorage.setItem("jwt", req.item["jwt"].toString());
      localStorage.setItem("refresh", req.item["refresh"].toString());
      localStorage.setItem("id", req.id.toString());

      Get.offAll(()=> MainScreen());

      showToast("Registration Successful".tr, true);
    }else{
      showToast(req.detail, false); 
  }

}

    Future<void> getDataFromGoogle() async {
  // Trigger the authentication flow
  final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

  // Obtain the auth details from the request
  final GoogleSignInAuthentication? googleAuth = await googleUser?.authentication;

  print(googleAuth);

  // Create a new credential
  final credential = GoogleAuthProvider.credential(
    accessToken: googleAuth?.accessToken,
    idToken: googleAuth?.idToken,
  );

  // Once signed in, return the UserCredential
    var d = await FirebaseAuth.instance.signInWithCredential(credential);

    final token = googleAuth?.idToken;

    final user = d.user;

    if(user == null) return;

    final email = user.email??"";
    final name = user.displayName??"";
    final googleImage = user.photoURL??"";

    nameController.text = name;
    emailController.text = email;
    image = googleImage;

    update();

}


}

enum UserType {
  dad,
  mom,
  relative,
  none
}