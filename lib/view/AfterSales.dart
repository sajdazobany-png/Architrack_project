import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/AfterSales_Controller.dart';

class AfterSalesServicePage extends StatelessWidget {
  final AfterSalesController controller = Get.put(AfterSalesController());

  AfterSalesServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.yellow[50],
      appBar: AppBar(
        title: const Text("خدمة ما بعد التسليم"),
        backgroundColor: Colors.yellow[700],
        centerTitle: true,
      ),
      body: Obx(() {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.yellow[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time, color: Colors.brown),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        controller.remainingDays > 0
                            ? "تبقى ${controller.remainingDays} يومًا من الصيانة المجانية"
                            : "انتهت فترة الصيانة المجانية",
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (controller.remainingDays > 0)
                Center(
                  child: ElevatedButton.icon(
                    onPressed: controller.openMaintenanceForm,
                    icon: const Icon(Icons.build_circle),
                    label: const Text("طلب صيانة"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellow[700],
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  ),
                ),
              const SizedBox(height: 30),
              const Text(
                "سجل طلبات الصيانة:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: controller.requests.isEmpty
                    ? const Center(child: Text("لا توجد طلبات صيانة حالياً"))
                    : ListView.separated(
                  itemCount: controller.requests.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final req = controller.requests[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 5,
                            offset: Offset(0, 3),
                          )
                        ],
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.yellow[700],
                          child: const Icon(Icons.home_repair_service, color: Colors.white),
                        ),
                        title: Text(req.note),
                        subtitle: Text("تاريخ الطلب: ${req.date}"),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
