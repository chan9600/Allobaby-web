import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/requests/subscriptionsApi.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/controllers/subscriptionController.dart';
import 'package:savemom/features/subscription/past_subscription_list.dart';


class Subscription extends StatefulWidget {
  const Subscription({super.key});

  @override
  State<Subscription> createState() => _SubscriptionState();
}

class _SubscriptionState extends State<Subscription> {
  final MainController controller = Get.put(MainController());

  final SubscriptionController subcontroller = Get.put(SubscriptionController());

  int index = 0;
  // Data models for subscription plans
  List<SubscriptionCategory> subscriptionCategories = [];
  bool isLoading = true;
  
  @override
  void initState() {
    super.initState();

    fetchSubscriptionPlans();
  }
  
  void fetchSubscriptionPlans() async {
    setState(() => isLoading = true);
    
    try {
      final response = await Subscriptionsapi.getSubscriptionsPlans();
      
      if (response.items != null) {
        // Sort the categories by order
        List<dynamic> sortedCategories = List.from(response.items);
        sortedCategories.sort((a, b) => a['order'].compareTo(b['order']));
        
        // Convert to our data model
        subscriptionCategories = sortedCategories.map((category) {
          // Sort the plans within each category
          List<dynamic> sortedPlans = List.from(category['subscription_plans'] ?? []);
          sortedPlans.sort((a, b) => a['order'].compareTo(b['order']));


          print(sortedPlans);
          
          return SubscriptionCategory(
            id: category['id'] ?? '',
            name: category['name'] ?? '',
            order: category['order'] ?? 0,
            subscriptionPlans: sortedPlans.map((plan) => SubscriptionPlan(
              id: plan['id'] ?? '',
              name: plan['name'] ?? '',
              description: plan['description'] ?? '',
              duration: plan['duration'] ?? 0,
              price: plan['price'] ?? 0,
              order: plan['order'] ?? 0,
              image: plan['image'] ?? '',
              moneySymbol:  '₹',//plan['moneySymbol'] ??
              details: List<String>.from(plan['details'] ?? []),
              features: List<String>.from(plan['features'] ?? []),
            )).toList(),
          );
        }).toList();
      }
    } catch (e) {
      print('Error fetching subscription plans: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final PrimaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Subscription".tr,
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: PrimaryColor,
        // centerTitle: true,

        actions: [
          TextButton.icon(
            icon: Icon(Icons.list_sharp),
            onPressed: (){
              Get.to(()=>PastSubscriptionList());

          }, label: Text("History".tr))
        ],
      ),
      body: Stack(
        children: [
          // Background decoration
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: PrimaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Main content
          isLoading 
          ? Center(child: CircularProgressIndicator(color: PrimaryColor))
          : SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Icon(Icons.verified, color: PrimaryColor, size: 28),
                      SizedBox(width: 10),
                      Text(
                        "Our Plans".tr,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Select the perfect subscription plan that suits your needs".tr,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 25),

                  // Plan Selection Section
                  Text(
                    "Available Plans".tr,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 20),
                  _tabSection(context),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: GetBuilder<SubscriptionController>(
        init: SubscriptionController(),
        builder: (controller) => 
          controller.plan != ""
            ? Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  
                  onPressed: controller.selectedPlanid == controller.currentPlan ? null : controller.subscribe,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:PrimaryColor,
                    foregroundColor: White,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,

                    
                  ),
                  child: Text(
                    controller.selectedPlanid == controller.currentPlan ?
                    "Current Plan".tr:

                    "Subscribe Now".tr,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
            : SizedBox(),
      ),
    
    
    );
  }

  Widget _tabSection(BuildContext context) {
    final PrimaryColor = Theme.of(context).primaryColor;
    
    if (subscriptionCategories.isEmpty) {
      return Center(
        child: Text(
          "No subscription plans available".tr,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),
      );
    }

    return DefaultTabController(
      length: subscriptionCategories.length,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(30),
            ),
            padding: EdgeInsets.all(5),
            child: TabBar(
              indicator: BoxDecoration(),
              onTap: (value) {
                // controller.planType = value.obs;
                setState(() {

                index = value;

                  
                });
                // controller.update();
              },
              indicatorColor: Colors.transparent,
              dividerHeight: 0,
              tabs: subscriptionCategories.map((category) {
                int indexc = subscriptionCategories.indexOf(category);

                return Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: index == indexc
                        ? PrimaryColor
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _getCategoryIcon(category.name),
                          size: 18,
                          color: index == indexc
                              ? White
                              : Colors.black54,
                        ),
                        SizedBox(width: 6),
                        Text(
                          category.name.tr,
                          style: TextStyle(
                            color: index == indexc
                                ? White
                                : Colors.black54,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          SizedBox(height: 20),
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.70,
            child: TabBarView(
              children: subscriptionCategories.map((category) {


                return Container(
                    padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).padding.bottom + kBottomNavigationBarHeight,
                    ),
                  child: _plansList(category.subscriptionPlans),
                );
              }).toList(),
            ),
          ),

        ],
      ),
    );
  }

  // Helper method to get appropriate icon for each category
  IconData _getCategoryIcon(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'monthly':
        return Icons.calendar_month;
      case 'yearly':
        return Icons.calendar_today;
      case 'weekly':
        return Icons.view_week;
      default:
        return Icons.access_time;
    }
  }

  // Widget to display subscription plans list
  Widget _plansList(List<SubscriptionPlan> plans) {
    if (plans.isEmpty) {
      return Center(
        child: Text(
          "No plans available in this category".tr,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),
      );
    }

    return ListView.separated(
      physics: BouncingScrollPhysics(),
      shrinkWrap: true,
      separatorBuilder: (context, index) => SizedBox(height: 16),
      itemCount: plans.length,
      itemBuilder: (context, index) {
        final plan = plans[index];
        final PrimaryColor = Theme.of(context).primaryColor;
        
        return GetBuilder<SubscriptionController>(
          init: SubscriptionController(),
          builder: (controller) => InkWell(
            onTap: () {
              controller.plan = plan.name.obs;
              controller.planPrice = plan.price;
              controller.selectedPlanid = plan.id;
              controller.update();
            },
            child: AnimatedContainer(
              duration: Duration(milliseconds: 300),
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: controller.selectedPlanid == plan.id ? PrimaryColor : Colors.grey[300]!,
                  width: controller.selectedPlanid == plan.id ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: controller.plan == plan.name 
                        ? PrimaryColor.withOpacity(0.2) 
                        : Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            plan.name.tr,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: controller.plan == plan.name ? PrimaryColor : Colors.black87,
                            ),
                          ),
                          if (plan.order == 1) // Highlight "most popular" plans
                            Container(
                              margin: EdgeInsets.only(top: 4),
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: PrimaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "Most Popular".tr,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: PrimaryColor,
                                ),
                              ),
                            ),
                        ],
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: controller.plan == plan.name ? PrimaryColor : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            plan.price!=0 ?
                            Icon(Icons.currency_rupee,
                            size: 16,
                            color: controller.plan == plan.name ? White : Colors.black87
                            ) : Container() ,

                            Text(
                              plan.price == 0 ? "Free".tr : "${plan.price}",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: controller.plan == plan.name ? White : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  // Display duration if applicable
                  if (plan.duration > 0)
                    Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        _formatDuration(plan.duration),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  
                  SizedBox(height: 15),
                  
                  // Description
                  if (plan.description.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Text(
                        plan.description.tr,
                        style: TextStyle(
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  
                  // Features list
                  if (plan.features.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: plan.features.map((feature) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: PrimaryColor,
                                size: 16,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  feature.tr,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  
                  // Details (if different from features)
                  if (plan.details.isNotEmpty && !_areListsEqual(plan.details, plan.features))
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 10),
                        Text(
                          "Additional Details".tr,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 8),
                        ...plan.details.map((detail) {
                          return Padding(
                            padding: EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: PrimaryColor.withOpacity(0.7),
                                  size: 16,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    detail.tr,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  
  // Helper to format duration
  String _formatDuration(int days) {
    if (days == 0) return "Lifetime".tr;
    if (days == 7) return "Weekly".tr;
    if (days >26 && days < 32) return "Monthly".tr;
    if (days == 365 || days == 366) return "Yearly".tr;
    if (days % 30 == 0) return "${days ~/ 30} ${"Months".tr}";
    return "$days ${"Days".tr}";
  }
  
  // Helper to compare lists
  bool _areListsEqual(List<String> list1, List<String> list2) {
    if (list1.length != list2.length) return false;
    for (int i = 0; i < list1.length; i++) {
      if (list1[i] != list2[i]) return false;
    }
    return true;
  }
}

// Data models for subscription plans
class SubscriptionCategory {
  final String id;
  final String name;
  final int order;
  final List<SubscriptionPlan> subscriptionPlans;
  
  SubscriptionCategory({
    required this.id,
    required this.name,
    required this.order,
    required this.subscriptionPlans,
  });
}

class SubscriptionPlan {
  final String id;
  final String name;
  final String description;
  final int duration;
  final int price;
  final int order;
  final String image;
  final String moneySymbol;
  final List<String> details;
  final List<String> features;
  
  SubscriptionPlan({
    required this.id,
    required this.name,
    required this.description,
    required this.duration,
    required this.price,
    required this.order,
    required this.image,
    required this.moneySymbol,
    required this.details,
    required this.features,
  });
}