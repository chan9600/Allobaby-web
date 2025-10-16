import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/subscriptionsApi.dart';
import 'package:intl/intl.dart';
import 'package:savemom/api/response.dart';

class PastSubscriptionList extends StatefulWidget {
  const PastSubscriptionList({super.key});

  @override
  State<PastSubscriptionList> createState() => _PastSubscriptionsPageState();
}

class _PastSubscriptionsPageState extends State<PastSubscriptionList> {
  late Future<APIResponse> paymentHistoryFuture;

  @override
  void initState() {
    super.initState();
    paymentHistoryFuture = Subscriptionsapi.getPaymentHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Past Subscriptions'.tr),
      ),
      body: FutureBuilder<APIResponse>(
        future: paymentHistoryFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: Colors.green),
            );
          }

          if (snapshot.hasError) {
            return _buildErrorContent(snapshot.error);
          }

          if (!snapshot.hasData || snapshot.data!.items == null) {
            return _buildEmptyContent();
          }

          List<dynamic> subscriptions = snapshot.data!.items;
          return Padding(
            padding: EdgeInsets.all(16),
            child: ListView.builder(
              itemCount: subscriptions.length,
              itemBuilder: (context, index) {
                final subscription = subscriptions[index];
                return _buildSubscriptionCard(subscription);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorContent(Object? error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red),
          SizedBox(height: 16),
          Text(
            'Error loading subscriptions'.tr,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 8),
          Text(
            error.toString().tr,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              setState(() {
                paymentHistoryFuture = Subscriptionsapi.getPaymentHistory();
              });
            },
            child: Text('Retry'.tr),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No subscriptions found'.tr,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionCard(Map<String, dynamic> subscription) {
    final plan = subscription['plan'];
    final startDate = DateTime.parse(subscription['start_date']);
    final expiryDate = DateTime.parse(subscription['expiry_date']);
    final now = DateTime.now();

    final daysRemaining = expiryDate.difference(now).inDays;
    final isExpired = daysRemaining < 0;
    final isActive = !isExpired && daysRemaining >= 0;

    final formattedStartDate = DateFormat('MMM d yyyy').format(startDate);
    final formattedExpiryDate = DateFormat('MMM d yyyy').format(expiryDate);

    return Card(
      child: Container(
        margin: EdgeInsets.only(bottom: 16),
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Price and Status Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: isActive
                            ? Colors.green
                            : (isExpired ? Colors.red : Colors.orange),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(
                        Icons.account_balance_wallet,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      '₹ ${plan['price']}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isActive
                        ? Colors.green
                        : (isExpired ? Colors.red : Colors.orange),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isActive
                            ? Icons.done
                            : (isExpired ? Icons.close : Icons.schedule),
                        color: Colors.white,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isActive
                            ? 'Active'.tr
                            : (isExpired
                                ? 'Expired'.tr
                                : 'Expiring Soon'.tr),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            _buildDetailRow(Icons.card_membership, 'Plan'.tr, plan['name']),
            SizedBox(height: 16),
            _buildDetailRow(
                Icons.schedule, 'Validity'.tr, '${plan['duration']} days'),
            SizedBox(height: 16),
            _buildDetailRow(
                Icons.event, 'Expires on'.tr, formattedExpiryDate),
            SizedBox(height: 16),
            _buildDetailRow(
                Icons.payment, 'Payment Date'.tr, formattedStartDate),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: const Color.fromARGB(255, 0, 0, 0),
        ),
        SizedBox(width: 16),
        Text(
          label.tr,
          style: TextStyle(
            fontSize: 14,
            color: const Color.fromARGB(255, 1, 1, 1),
            fontWeight: FontWeight.w400,
          ),
        ),
        Spacer(),
        Text(
          value.tr,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
          textAlign: TextAlign.start,
        ),
      ],
    );
  }
}
