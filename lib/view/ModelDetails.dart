import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/ModelDetails_controller.dart';

class ModelDetailsView extends StatelessWidget {
  final ModelDetailsController controller = Get.put(ModelDetailsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text('model details'.tr),
        centerTitle: true,
        backgroundColor: Colors.amber.shade600,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.amber));
        } else if (controller.errorMessage.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                controller.errorMessage.value,
                style: const TextStyle(fontSize: 18, color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ),
          );
        } else if (controller.modelName.isEmpty) {
          return  Center(
            child: Text(
              'there is no data'.tr,
              style: TextStyle(fontSize: 18, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          );
        } else {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // واجهة الصور
                Obx(() => Container(
                  height: 300,
                  child: PageView.builder(
                    itemCount: controller.modelImages.length,
                    itemBuilder: (context, index) {
                      return Image.network(
                        controller.modelImages[index],
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(child: CircularProgressIndicator());
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(child: Icon(Icons.broken_image, size: 100));
                        },
                      );
                    },
                  ),
                )),

                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // الاسم والوصف
                      Obx(() => Text(
                        controller.modelName.value,
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber.shade600),
                      )),
                      const SizedBox(height: 8),
                      Obx(() => Text(
                        controller.modelDescription.value,
                        style: TextStyle(
                            fontSize: 18, color: Colors.grey.shade700),
                      )),
                      const SizedBox(height: 24),

                      // بطاقة المواصفات
                      Card(
                        elevation: 4,
                        color: Colors.amber.shade50,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                               Text(
                                'specification'.tr,
                                style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87),
                              ),
                              const Divider(color: Colors.amber, thickness: 1),
                              const SizedBox(height: 8),

                              Obx(() => ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: controller.specifications.length,
                                itemBuilder: (context, index) {
                                  String key = controller.specifications.keys.elementAt(index);
                                  String value = controller.specifications[key]!;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                                    child: Row(
                                      children: [
                                        Icon(Icons.check_circle, color: Colors.amber.shade600, size: 20),
                                        const SizedBox(width: 10),
                                        Text(
                                          '$key: ',
                                          style: const TextStyle(fontWeight: FontWeight.w600),
                                        ),
                                        Expanded(child: Text(value)),
                                      ],
                                    ),
                                  );
                                },
                              )),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // زر الطلب
                      Obx(() => ElevatedButton(
                        onPressed: controller.isOrdering.value ? null : () => controller.orderModel(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber.shade600,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: controller.isOrdering.value
                            ? const CircularProgressIndicator(color: Colors.white)
                            :  Text(
                          'request same design'.tr,
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      )),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
      }),
    );
  }
}