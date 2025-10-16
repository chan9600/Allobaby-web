import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/Config/text_style.dart';
import 'package:savemom/components/drop_down.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/features/signin/controller/signup_controller.dart';
import 'package:savemom/utils/image_utils.dart';

class InitialDetails extends StatefulWidget {

  

  InitialDetails({super.key});

  @override
  State<InitialDetails> createState() => _InitialDetailsState();
}

class _InitialDetailsState extends State<InitialDetails> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    Get.find<Signupcontroller>().getDataFromGoogle();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = getPrimaryColor(context);
    return Scaffold(
      appBar: AppBar(
        title: Text("Profile".tr, style: TextStyle(color: primaryColor)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: primaryColor),

      ),
      body: GetBuilder<Signupcontroller>(
        init: Signupcontroller(),
        builder: (controller) => SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Center(
                  child: Stack(
                    alignment: AlignmentDirectional.bottomEnd,
                    children: [
                      GestureDetector(
                        onTap: () {
                        },
                        child: renderUserImage(controller.image, 58),
                      ),
                      SizedBox(
                        height: 38,
                        width: 38,
                        child: FloatingActionButton(
                          heroTag: "image",
                          elevation: 0,
                          backgroundColor: primaryColor,
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              barrierColor: Colors.black12.withOpacity(0.5),
                              builder: (BuildContext context) => Container(
                                padding: EdgeInsets.symmetric(vertical: 18.0),
                                color: White,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Choose photo from :".tr,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700, fontSize: 18),
                                    ),
                                    FloatingActionButton(
                                      elevation: 0,
                                      tooltip: "Camera",
                                      onPressed: () {
                                        Imageutils.getImageFromCamera(context).then((file) {
                                          if (file != null) {
                                            controller.image = file[0] as String;
                                            controller.update();
                                          }
                                        });
                                      },
                                      backgroundColor: Colors.amberAccent,
                                      child: Image.asset(
                                        'assets/General/camera.png',
                                        scale: 16,
                                      ),
                                    ),
                                    FloatingActionButton(
                                      elevation: 0,
                                      focusColor: Colors.greenAccent,
                                      tooltip: "Gallery",
                                      onPressed: () {
                                        Imageutils.getImageFromGallery(context).then((file) {
                                          if (file != null) {
                                            controller.image = file[0] as String;
                                            controller.update();
                                          }
                                        });
                                      },
                                      backgroundColor: Colors.indigoAccent,
                                      child: Image.asset(
                                        'assets/General/gallery.png',
                                        scale: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          child: Icon(Icons.camera_alt_rounded, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 32),
                // Contact Info Section
                Text(
                  "Contact Information".tr,
                  style: subHeadingStyle(context).copyWith(
                    color: primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12),
                Card(
                  elevation: 0,
                  color: Colors.grey[100],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Phone Number".tr,
                          style: TextStyle(
                              color: primaryColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w500),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '+91 ${controller.phone.text}',
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 28),
                // Profile Details Section
                Text(
                  "Profile Details".tr,
                  style: subHeadingStyle(context,
                    color: primaryColor,
                    fontWeight: FontWeight.w600,)
                ),
                SizedBox(height: 14),
                detailsForm(_formKey, controller, context),
                SizedBox(height: 24),
                // Finish Button
                Row(
                  children: [
                    Spacer(),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(100, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                        ),
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            // print(controller.familyId);
                            Loadingbar.use("Joining Savemom !", 
                            controller.createUser);
                          }
                        },
                        child: Text(("Finish".tr).toUpperCase()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Form detailsForm(
  GlobalKey<FormState> formKey,
  Signupcontroller initialDetailsController,
  BuildContext context,
) {
  return Form(
    key: formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Name
        TextFormField(
          controller: initialDetailsController.nameController,
          decoration: InputDecoration(
            labelText: "Enter your Name".tr,
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your name'.tr;
            }
            return null;
          },
        ),
        SizedBox(height: 12),
        // Email
        // TextFormField(
        //   controller: initialDetailsController.emailController,
        //   decoration: InputDecoration(
        //     labelText: "Enter Email Id".tr,
        //     border: OutlineInputBorder(),
        //   ),
        // ),
        // SizedBox(height: 12),
        // Gender & Age
        Row(
          children: [
            Flexible(
              child: DropDownCustom(
                options: ["Male".tr, "Female".tr],
                label: "Gender",
                onChanged: (v) {
                  initialDetailsController.gender = v;
                },
                value: initialDetailsController.gender,
                disabled: (initialDetailsController.userType == UserType.mom || initialDetailsController.userType == UserType.dad),
              ),
            ),
            SizedBox(width: 8),
            Flexible(
              child: TextFormField(
                controller: initialDetailsController.ageController,
                decoration: InputDecoration(
                  labelText: "Age".tr,
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter age'.tr;
                  }
                  if (value.length > 2 || int.parse(value) < 16) {
                    return 'Please enter correct age'.tr;
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
      ],
    ),
  );
}
