import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/OTPApi.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/family/family_home.dart';
import 'package:savemom/api/requests/familyApi.dart';
import 'package:savemom/features/main_screen.dart';

class MotherAddWidget extends StatefulWidget {
  final String familyID;

  const MotherAddWidget({Key? key, required this.familyID}) : super(key: key);

  @override
  State<MotherAddWidget> createState() => _MotherAddWidgetState();
}

class _MotherAddWidgetState extends State<MotherAddWidget> {
  int currentStep = 0;
  
  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  
  // State variables
  String pregnancyStatus = 'Pregnant';
  int? otpId;
  bool otpSent = false;
  String? otpError;
  String? otpSendError;
  bool isLoading = false;



  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    ageController.dispose();
    dateController.dispose();
    otpController.dispose();
    super.dispose();
  }

  bool _validateStep1() {
    return nameController.text.trim().isNotEmpty &&
           ageController.text.trim().isNotEmpty &&
           dateController.text.trim().isNotEmpty;
  }

  bool _validateStep2() {
    return phoneController.text.trim().length == 10 &&
           otpSent &&
           otpController.text.trim().isNotEmpty;
  }

  Future<void> _sendOtp() async {
    if (phoneController.text.length != 10) {
      setState(() {
        otpSendError = 'Please enter a valid phone number';
      });
      return;
    }

    setState(() {
      isLoading = true;
    });

    final req = await Otpapi.sendOtp(phoneController.text.trim(), "91");
    
    setState(() {
      isLoading = false;
    });

    if (req.success) {
      otpId = req.id;
      showTextToast('OTP sent successfully', true, context);
      setState(() {
        otpSent = true;
        otpSendError = null;
      });

      setState(() {
        
      });
    } else {
      setState(() {
        otpSendError = req.detail;
      });
      showTextToast(otpSendError!, false, context);
    }
  }

  

  Future<void> _submitForm() async {

    if(isLoading) return;

    if (!_validateStep2()) {
      showTextToast('Please fill all fields correctly', false, context);
      return;
    }

    if (otpSent && otpController.text.trim().isEmpty) {
      setState(() {
        otpError = 'OTP is required';
      });
      return;
    } else {
      setState(() {
        otpError = null;
      });
    }

    setState(() {
      isLoading = true;
    });

    final response = await Familyapi.createMother(
      name: nameController.text,
      phone: phoneController.text,
      age: ageController.text,
      date: dateController.text,
      familyID: widget.familyID,
      otpid: otpId!,
      otp: otpController.text.trim(),
    );

    setState(() {
      isLoading = false;
    });

    if (response.success == true) {
      Get.find<MainController>().loadProfileData();
      Get.off(() => MainScreen());
      showTextToast('Mother added successfully!', true, context);
    } else {
      showTextToast(response.detail, false, context);
    }
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Image.asset(
          'assets/info/male_hold_hand_female.png',
          
          width: double.infinity,
          fit: BoxFit.cover,
        ),


        Text('Name'.tr, style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
        const SizedBox(height: 6),
        SizedBox(
          height: 45,
          child: TextField(
            controller: nameController,
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.person, color: Color(0xffFF626F)),
              contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              hintText: 'Enter name'.tr,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text('Age'.tr, style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
        const SizedBox(height: 6),
        SizedBox(
          height: 45,
          child: TextField(
            controller: ageController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.cake, color: Color(0xffFF626F)),
              contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              hintText: 'Enter age'.tr,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          pregnancyStatus == 'Have a Baby' ? 'Delivery Date'.tr : 'LMP Date'.tr,
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 45,
          child: TextField(
            controller: dateController,
            readOnly: true,
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.calendar_today_outlined, color: Color(0xffFF626F)),
              contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              hintText: pregnancyStatus == 'Have a Baby'
                  ? 'Select delivery date'.tr
                  : 'Select LMP date'.tr,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onTap: () async {
              DateTime? picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() {
                  dateController.text = picked.toLocal().toString().split(' ')[0];
                });
              }
            },
          ),
        ),
        const SizedBox(height: 16),
        Text(
          pregnancyStatus == 'Have a Baby'
              ? 'The date of delivery'.tr
              : 'The first day of last period'.tr,
          style: TextStyle(color: Color(0xff969BAB), fontSize: 12),
        ),

        const SizedBox(height: 16),

      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
                Image.asset(
          'assets/info/male_female_laugh.png',
          
          width: double.infinity,
          fit: BoxFit.cover,
        ),
        Text('Phone'.tr, style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 45,
                child: TextField(
                  maxLength: 10,
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.phone, color: Color(0xffFF626F)),
                    contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                    hintText: 'Enter phone number'.tr,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: otpSent || isLoading ? null : _sendOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: otpSent ? Colors.grey : const Color(0xffFF626F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                minimumSize: const Size(80, 45),
              ),
              child: isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      otpSent ? 'OTP Sent'.tr : 'Send OTP'.tr,
                      style: const TextStyle(color: Colors.white),
                    ),
            ),
          ],
        ),
        if (otpSendError != null)
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 2),
            child: Text(otpSendError!.tr, style: TextStyle(color: Colors.red, fontSize: 12)),
          ),
        if (otpSent) ...[
          const SizedBox(height: 12),
          Text('OTP'.tr, style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
          const SizedBox(height: 6),
          SizedBox(
            height: 45,
            child: TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.lock, color: Color(0xffFF626F)),
                contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                hintText: 'Enter OTP'.tr,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                errorText: otpError,
              ),
            ),
          ),

        ],

          SizedBox(height: 24,)

      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Mother to Family'.tr),

      ),
      body: Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: const Color(0xffFF626F),
          ),
        ),
        child: Stepper(
          type: StepperType.horizontal,
          currentStep: currentStep,
          controlsBuilder: (context, details) {
            return Row(
              children: [
                if (details.stepIndex == 0)
                  ElevatedButton(
                    onPressed: _validateStep1()
                        ? () {
                            setState(() {
                              currentStep = 1;
                            });
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xffFF626F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'Next'.tr,
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                if (details.stepIndex == 1) ...[
                  ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xffFF626F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        :  Text(
                            'Add Mother'.tr,
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        currentStep = 0;
                      });
                    },
                    child:  Text(
                      'Back'.tr,
                      style: TextStyle(color: Color(0xffFF626F)),
                    ),
                  ),
                ],
              ],
            );
          },
          steps: [
            Step(
              title: Text('Information'.tr),
              content: _buildStep1(),
              isActive: currentStep >= 0,
              state: currentStep > 0
                  ? StepState.complete
                  : currentStep == 0
                      ? StepState.indexed
                      : StepState.disabled,
            ),
            Step(
              title:  Text('Phone Verification'.tr),
              content: _buildStep2(),
              isActive: currentStep >= 1,
              state: currentStep > 1
                  ? StepState.complete
                  : currentStep == 1
                      ? StepState.indexed
                      : StepState.disabled,
            ),
          ],
        ),
      ),
    );
  }
}
