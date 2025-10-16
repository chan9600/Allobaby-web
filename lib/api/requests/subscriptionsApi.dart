

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class Subscriptionsapi {


    static Future<APIResponse> getSubscriptionsPlans() async {

    final response = await newGetRequest("/subscription/getsubscriptions");

    return response; 

  }


      static Future<APIResponse> getMyPlan() async {

    final response = await newGetRequest("/subscription/get_my_plan");

    return response; 

  }


        static Future<APIResponse> createOrder(provider,planId) async {

    final response = await newPostRequest("/subscription/create-order",{
      "provider":provider,
      "plan_id":planId
    });

    return response; 

  }



        static Future<APIResponse> completeOrder(data,id) async {

    final response = await newPostRequest("/subscription/complete_order",{
      "data":data,
      "id":id
    });

    return response; 
  }


        static Future<APIResponse> getPaymentHistory() async {

    final response = await newGetRequest("/subscription/history");

    print(response.items);

    return response; 

  }

}
