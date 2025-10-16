import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/api/requests/familyApi.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/features/signin/controller/signup_controller.dart';
import 'package:savemom/features/signin/signup/Initial/InitialDetails.dart';
import 'package:savemom/model/entity.dart';


class FamilyCodeScreen extends StatefulWidget {
  const FamilyCodeScreen({super.key});

  @override
  State<FamilyCodeScreen> createState() => _FamilyCodeScreenState();
}

class _FamilyCodeScreenState extends State<FamilyCodeScreen> {
  final _formKey = GlobalKey<FormState>();
  final controller = Get.put(Signupcontroller());
  Entity? momEntity;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    controller.familyCodeController.addListener(_onCodeChanged);
  }

  @override
  void dispose() {
    controller.familyCodeController.removeListener(_onCodeChanged);
    super.dispose();
  }

  void _onCodeChanged() async {
    final code = controller.familyCodeController.text.trim();
    if (code.length == 6 && momEntity == null && !isLoading) {
      setState(() { isLoading = true; });
      var res = await Familyapi.checkFamilyCode(code);
      setState(() { isLoading = false; });
      if (res.success == true && res.item["mother"] != null) {

        setState(() {
          momEntity = Entity.fromJson(res.item["mother"]);
          controller.familyId = res.id.toString();
        });
      } else {
        setState(() {
          momEntity = null;
        });
        showTextToast(res.detail ?? "Mother not found", false, context);
      }
    } else if (code.length < 6 && momEntity != null) {
      setState(() { momEntity = null; });
    }
  }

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
            child: Form(
              key: _formKey,
              child: Center(
                child: SizedBox(
                  width: width<600?double.infinity:600,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 32),
                      Text(
                        "Enter Family Code".tr,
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
                        "Please enter your family code to continue".tr,
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 40),
                      Center(
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: primaryColor,
                              width: 1.5,
                            ),
                          ),
                          child: TextFormField(
                            controller: controller.familyCodeController,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: "Enter code".tr,
                            ),
                            style: TextStyle(fontSize: 18),
                            keyboardType: TextInputType.name,
                            maxLength: 6,
                            buildCounter: (context, {required int currentLength, required bool isFocused, required int? maxLength}) => null,
                          ),
                        ),
                      ),
                      if (isLoading)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      if (momEntity != null)
                        ...[
                          SizedBox(height: 8),
                          
                          ListTile(
                          contentPadding: const EdgeInsets.all(20.0),
                          leading: renderUserImage(
                            momEntity!.image,
                            24,
                          ),
                          title: Text(
                            momEntity!.name.tr,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        
                          subtitle: Text("Mother Found".tr),
                        ),],
                      
                      
                      SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Get.to(()=> InitialDetails());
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
                                ("Skip".tr).toUpperCase(),
                                style: TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          Spacer(),
                          ElevatedButton(
                            onPressed: momEntity != null
                              ? () {
                                  Get.to(()=> InitialDetails());
                                }
                              : null,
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
        ),
      ),
    );
  }
}