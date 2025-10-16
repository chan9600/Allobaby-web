
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/components/drop_down.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/edit_profile_controller.dart';
import 'package:savemom/utils/image_utils.dart';
import 'package:savemom/utils/pincode.dart';

class EditProfile extends StatelessWidget {
  EditProfile({super.key}) {
    Get.lazyPut<EditProfileController>(() => EditProfileController());
  }

  @override
  Widget build(BuildContext context) {
    final EditProfileController userController = Get.put(EditProfileController());

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text("My Profile".tr),
          actions: [
            IconButton(
              icon: Icon(Icons.check),
              onPressed: () async {

                if (userController.name.text.isEmpty) {
                  showTextToast("Please enter your name".tr, false,context);
                  return;
                }

                Loadingbar.use("Updating User ..", () async {
                  await userController.updateProfile();
                  userController.update();
                });
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          keyboardDismissBehavior:  ScrollViewKeyboardDismissBehavior.onDrag,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfileImageSection(context, userController),
                  SizedBox(height: 18.0),
                  _buildSectionTitle(context, 'Personal Information'.tr),
                  SizedBox(height: 16.0),
                  _buildTextField(
                    controller: userController.name,
                    label: "Name".tr,
                    validatorMsg: 'Please enter Name'.tr,
                    onChanged: (value) => userController.setUpdateData("name", value),
                  ),
                  SizedBox(height: 12.0),
                  _buildTextField(
                    controller: userController.email,
                    label: "Email".tr,
                    validatorMsg: 'Please enter Email'.tr,
                    onChanged: (value) => userController.setUpdateData("email", value),
                  ),
                  SizedBox(height: 12.0),
                  _buildTextField(
                    controller: userController.phone,
                    label: "Phone".tr,
                    maxLength: 10,
                    validatorMsg: 'Please enter Phone Number'.tr,
                    keyboardType: TextInputType.phone,
                    onChanged: (value) => userController.setUpdateData("phone", value),
                  ),
                  SizedBox(height: 12.0),
      
                    DropDownCustom(options: [
                    "Male".tr,
                    "Female".tr,
                  ], label: "Gender", onChanged: (value) {
                    userController.gender = value;
                    userController.setUpdateData("gender", value?.toLowerCase());
                    userController.update();
                  }, value: userController.gender),
      
                  SizedBox(height: 20.0),
                  _buildSectionTitle(context, 'Address Details'.tr),
                  SizedBox(height: 16.0),
                  _buildTextField(
                    controller: userController.adline1,
                    label: "Address Line 1".tr,
                    validatorMsg: 'Please enter Address Line 1'.tr,
                    onChanged: (value) => userController.setUpdateData("adline1", value),
                  ),
                  SizedBox(height: 12.0),
                  _buildTextField(
                    controller: userController.adline2,
                    label: "Address Line 2".tr,
                    onChanged: (value) => userController.setUpdateData("adline2", value),
                  ),
                  SizedBox(height: 12.0),
                  _buildTextField(
                    controller: userController.city,
                    label: "City".tr,
                    validatorMsg: 'Please enter City'.tr,
                    onChanged: (value) => userController.setUpdateData("city", value),
                  ),
                  SizedBox(height: 12.0),
                  _buildPincodeField(userController),
      
              if(userController.healthData != null) 
              GetBuilder<EditProfileController>(
                builder: (controller) => _buildHealthSection(context, controller),
              ),
              
              if(userController.healthData != null)
                          GetBuilder<EditProfileController>(
                builder: (controller) => _buildPregnancyStatusSection(context, controller),
              ),
              
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileImageSection(BuildContext context, EditProfileController userController) {
    return Center(
      child: Column(
        children: [
          Stack(
            alignment: AlignmentDirectional.bottomEnd,
            children: [
              GestureDetector(
                onTap: () => showDialog(
                  context: context,
                  builder: (BuildContext context) => SizedBox(
                    height: Get.height / 2,
                    width: Get.width / 2,
                    child: GetBuilder<EditProfileController>(
                      builder: (controller) {
                        return controller.image != null
                            ? CachedNetworkImage(
                                imageUrl: controller.image!,
                                errorWidget: (context, url, error) =>
                                    Image.asset("assets/placeholder.webp"),
                              )
                            : Image.asset("assets/placeholder.webp");
                      },
                    ),
                  ),
                ),
                child: GetBuilder<EditProfileController>(
                  builder: (controller) => renderUserImage(controller.image, 64.0),
                ),
              ),
              SizedBox(
                height: 50,
                width: 50,
                child: FloatingActionButton(
                  heroTag: "image",
                  elevation: 0,
                  backgroundColor: Theme.of(context).primaryColor,
                  child: Icon(Icons.camera_alt_rounded, color: Colors.white),
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      barrierColor: Colors.transparent,
                      builder: (BuildContext context) => Container(
                        padding: EdgeInsets.symmetric(vertical: 18.0),
                        color: Colors.white,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              "Choose Photo from :".tr,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                            ),
                            FloatingActionButton(
                              elevation: 0,
                              tooltip: "Camera".tr,
                              backgroundColor: Colors.amberAccent,
                              onPressed: () async {
                                final url = await Imageutils.getImageFromCamera(context);
                                if (url != null) {
                                  userController.image = url[0] as String;
                                  userController.setUpdateData("image", url[0] as String);
                                  userController.update();
                                  Navigator.pop(context);
                                }
                              },
                              child: Image.asset(
                                'assets/General/camera.png',
                                scale: 16,
                              ),
                            ),
                            FloatingActionButton(
                              elevation: 0,
                              tooltip: "Gallery".tr,
                              backgroundColor: Colors.indigoAccent,
                              onPressed: () async {
                                Loadingbar.use("Updating Profile Image", () async {
                                  final url = await Imageutils.getImageFromGallery(context);
                                  if (url != null) {
                                    userController.image = url[0] as String;
                                    userController.setUpdateData("image", url[0] as String);
                                    userController.update();
                                  }
                                  Navigator.pop(context);
                                });
                              },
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
                ),
              ),
            ],
          ),
          SizedBox(height: 20.0),
          
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title.tr,
      style: TextStyle(
        fontSize: 18,
        color: Theme.of(context).primaryColor,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? validatorMsg,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLength: maxLength,
      validator: validatorMsg != null
          ? (value) {
              if (value == null || value.isEmpty) {
                return validatorMsg;
              }
              return null;
            }
          : null,
      decoration: InputDecoration(
        labelText: label.tr,
        // border: const OutlineInputBorder(),
      ),
      onChanged: onChanged,
    );
  }

  Widget _buildPincodeField(EditProfileController userController) {
    return TextFormField(
      controller: userController.pincode,
      maxLength: 6,
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Enter Pincode'.tr;
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: "Pincode".tr,
        border: const OutlineInputBorder(),
      ),
      onChanged: (value) async {
        if (value.length == 6) {
          userController.setUpdateData("pincode", value);
          try {
            final pincodes = await searchPincode(value);
            userController.adline2.text = pincodes.elementAt(0);
            userController.city.text = pincodes.elementAt(1);
            userController.setUpdateData("city", pincodes.elementAt(1));
            userController.setUpdateData("adline2", pincodes.elementAt(0));
          } catch (e) {
            showToast(e as String, false);
          }
        }
      },
    );
  }

  Widget _buildHealthSection(BuildContext context, EditProfileController userController) {
    final healthData = userController.healthData!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'Health Information'.tr),
        SizedBox(height: 16.0),

                TextFormField(
          initialValue: healthData.rchId ?? '',
          decoration: InputDecoration(
            labelText: "RCH ID".tr,
            border: const OutlineInputBorder(),
          ),
          onChanged: (value) {
            healthData.rchId = value;
          },
        ),

        SizedBox(height: 12.0),
        TextFormField(
          initialValue: healthData.height?.toString() ?? '',
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: "Height (cm)".tr,
            border: const OutlineInputBorder(),
          ),
          onChanged: (value) {
            healthData.height = double.tryParse(value);
          },
        ),
        SizedBox(height: 12.0),
        TextFormField(
          initialValue: healthData.weight?.toString() ?? '',
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: "Weight (kg)".tr,
            border: const OutlineInputBorder(),
          ),
          onChanged: (value) {
            healthData.weight = double.tryParse(value);
          },
        ),




      ],
    );
  }



Widget _buildPregnancyStatusSection(BuildContext context, EditProfileController userController) {
  final healthData = userController.healthData!;
  
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(height: 20.0),
      _buildSectionTitle(context, 'Pregnancy Status'),
      SizedBox(height: 16.0),
      DropDownCustom(
        disabled: true,
        options: [
          "pregnant",
          "notpregnant",
          "withbaby"
        ], label: "Pregnancy Status", onChanged: (value) {
          healthData.pregnancyStatus = value;
          userController.update();
        }, value: healthData.pregnancyStatus?.toUpperCase().tr),

      SizedBox(height: 16.0),
      
      // Show fields based on pregnancy status
  if (healthData.pregnancyStatus == "notpregnant") ...[
        GestureDetector(
          onTap: () async {
            double initialValue = healthData.averageCycle ?? 28;
            double selectedValue = await showDialog<double>(
              context: context,
              builder: (context) {
                double tempValue = initialValue;
                return AlertDialog(
                  title: Text("Average Cycle Length (days)".tr),
                  content: StatefulBuilder(
                    builder: (context, setState) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Slider(
                            value: tempValue,
                            min: 25,
                            max: 40,
                            divisions: 15,
                            label: tempValue.round().toString(),
                            onChanged: (value) {
                              setState(() {
                                tempValue = value;
                              });
                            },
                          ),
                          Text("${tempValue.round()} days"),
                        ],
                      );
                    },
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, initialValue),
                      child: Text("Cancel".tr),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, tempValue),
                      child: Text("OK".tr),
                    ),
                  ],
                );
              },
            ) ?? initialValue;
            healthData.averageCycle = selectedValue;
            userController.update();
          },
          child: AbsorbPointer(
            child: TextFormField(
              controller: TextEditingController(
                text: (healthData.averageCycle?.round() ?? 28).toString(),
              ),
              decoration: InputDecoration(
                labelText: "Average Cycle Length (days)".tr,
                border: const OutlineInputBorder(),
                suffixIcon: Icon(Icons.edit),
              ),
              enabled: false,
            ),
          ),
        ),
        
        SizedBox(height: 12.0),
        GestureDetector(
          onTap: () async {
            DateTime initialDate = healthData.lmpDate ?? DateTime.now();
            DateTime? picked = await showDatePicker(
              context: context,
              initialDate: initialDate,
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
            );
            if(picked!=null){
healthData.lmpDate = picked;
            userController.update();
            }
            
            
                    },
          child: AbsorbPointer(
            child: TextFormField(
         
              controller: TextEditingController(
          text: healthData.lmpDate != null
              ? healthData.lmpDate!.toLocal().toString().split(' ')[0]
              : '',
              ),
              decoration: InputDecoration(
          labelText: "LMP Date".tr,
          border: const OutlineInputBorder(),
          suffixIcon: Icon(Icons.calendar_today),
              ),
            ),
          ),
        ),
  ] else if (healthData.pregnancyStatus == "withbaby") ...[
        GestureDetector(
          onTap: () async {
            // DateTime initialDate = healthData.lastDeliveryDate ?? DateTime.now();
            // DateTime? picked = await showDatePicker(
            //   context: context,
            //   initialDate: initialDate,
            //   firstDate: DateTime(1900),
            //   lastDate: DateTime.now(),
            // );
            // if (picked != null) {
            //   healthData.lastDeliveryDate = picked;
            //   userController.update();
            // }
          },
          child: AbsorbPointer(
            child: TextFormField(
              enabled: false,
              controller: TextEditingController(
                text: healthData.lastDeliveryDate != null
                    ? healthData.lastDeliveryDate!.toLocal().toString().split(' ')[0]
                    : '',
              ),
              decoration: InputDecoration(
                labelText: "Last Delivery Date".tr,
                border: const OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
            ),
          ),
        ),
  ] else if (healthData.pregnancyStatus == "pregnant") ...[
        GestureDetector(
          onTap: () async {
            // DateTime initialDate = healthData.lmpDate ?? DateTime.now();
            // DateTime? picked = await showDatePicker(
            //   context: context,
            //   initialDate: initialDate,
            //   firstDate: DateTime(1900),
            //   lastDate: DateTime.now(),
            // );
            // if (picked != null) {
            //   healthData.lmpDate = picked;
            //   // Calculate EDDate based on LMP date (280 days or 40 weeks)
            //   healthData.edDate = picked.add(Duration(days: 280));
            //   userController.update();
            // }
          },
          child: AbsorbPointer(
            child: TextFormField(
              enabled: false,
              controller: TextEditingController(
                text: healthData.lmpDate != null
                    ? healthData.lmpDate!.toLocal().toString().split(' ')[0]
                    : '',
              ),
              decoration: InputDecoration(
                labelText: "LMP Date".tr,
                border: const OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
            ),
          ),
        ),
        SizedBox(height: 12.0),
        TextFormField(
          enabled: false,
          controller: TextEditingController(
            text: healthData.edDate != null
                ? healthData.edDate!.toLocal().toString().split(' ')[0]
                : '',
          ),
          readOnly: true,
          decoration: InputDecoration(
            labelText: "Expected Delivery Date".tr,
            border: const OutlineInputBorder(),
          ),
        ),
      ],
      SizedBox(height: 20.0),
    ],
  );
}

}


