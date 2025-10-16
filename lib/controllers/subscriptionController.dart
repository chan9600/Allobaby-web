
import 'package:get/get.dart';
import 'package:savemom/api/requests/subscriptionsApi.dart';

import 'package:savemom/components/snackbar.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class SubscriptionController extends GetxController {


  final razorpay = Razorpay();

  

  String? currentPlan;
  String? currentPlanName;

  Future<void> fetchPlan() async {

       final d = await Subscriptionsapi.getMyPlan();

       print(d.item);

       if(d.success && d.item!=null){

        currentPlan = d.item["subscription_plan_id"];

        currentPlanName = d.item?["plan"]?["name"];

        selectedPlanid = d.item["subscription_plan_id"];

        update();

       }

  }

    void _handlePaymentSuccess(PaymentSuccessResponse response) async {
  // Do something when payment succeeds

  print(response.data);

  final req = await Subscriptionsapi.completeOrder(response.data, transactionId);


  if(req.success){

    await fetchPlan();

    Get.back();


  }

  showToast(req.detail, req.success);

  

}

    void _handlePaymentFailed(PaymentFailureResponse response) async {
  // Do something when payment succeeds

  print(response.code);


}


    RxString? plan ;
  int? planPrice;
  String? selectedPlanid;



  String? transactionId;


  Future<void> subscribe () async {

    if(selectedPlanid!=null){


      final req = await Subscriptionsapi.createOrder("razorpay", selectedPlanid);

      showToast(req.detail, req.success);


      if(req.success && req.id!=null && planPrice!=null){

        transactionId = req.id;

          var options = {
          'key': 'rzp_test_QngDWkEyq4tvKe',
          'amount': planPrice!*100,
          'name': 'Acme Corp.',
          'description': 'Fine T-Shirt',
          'prefill': {
            'contact': '8888888888',
            'email': 'test@razorpay.com'
          }
        };


        razorpay.open(options);

        razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);

        razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentFailed);

        
      }
      

    }



  }



  @override
  void onInit(){
    super.onInit();

    fetchPlan();
  }

}