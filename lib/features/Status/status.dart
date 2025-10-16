// status_page.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get_instance/get_instance.dart';
import 'package:get/state_manager.dart';
import 'package:get/utils.dart';
import 'package:savemom/api/requests/ContentApi.dart';
import 'package:savemom/model/home_content.dart';
import 'status_view.dart';

class StatusPage extends StatefulWidget {
  const StatusPage({super.key});

  @override
  _StatusPageState createState() => _StatusPageState();
}

class _StatusPageState extends State<StatusPage> {

  StatusController controller = Get.put(StatusController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text(
          'Status'.tr,
          style: TextStyle(
            color: Color(0xFF3C3C43),
            // fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Container(
            color: Colors.grey.shade200,
            height: 1,
          ),
        ),
      ),
      body: Obx(()=> controller.loading.value ? Center(
        child: CircularProgressIndicator()) :
          GetBuilder<StatusController>(
            builder: (context) {
              return ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 12),
                itemCount: controller.ls.length,
                itemBuilder: (context, index) {
                  final status = controller.ls[index];
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => StatusViewPage(
                            initialIndex: index,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.grey.shade200,
                            width: 0.5,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          // Leading image - much larger circular image
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.teal, width: 2),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(40),
                              child: CachedNetworkImage(
                                imageUrl:
                                status.imageUrl ?? "",
                                width: 76,
                                height: 76,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          
                          // Title and subtitle
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  status.title.tr,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF333333),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    // ClipRRect(
                                    //   borderRadius: BorderRadius.circular(12),
                                    //   child: Image.asset(
                                    //     'assets/Status-Demo/logo.jpg', // Path to your logo image
                                    //     width: 24,
                                    //     height: 24,
                                    //     fit: BoxFit.cover,
                                    //   ),
                                    // ),
                                    const SizedBox(width: 8),
                                    Text(
                                      status.contentType.tr,
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '• ${_formatDate(
                                        DateTime.parse
                                        (status.createdAt))}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }
          )
        
      ),
      backgroundColor: Colors.white,
    );
  }

  String _formatDate(DateTime date) {
    return 'Apr ${date.day}, ${date.year}';
  }
}

class StatusController extends GetxController {

  List<HomeContent> ls = [];

  RxBool loading = true.obs;

  fetchContent() async {
    ls = await Contentapi.getStatus();
    print("Statuses");
    print(ls);

    loading.value = false;
    update();
  }

  @override
  void onInit() {
    super.onInit();

    fetchContent();
  }

}
