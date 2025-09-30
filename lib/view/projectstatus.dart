
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import '../controller/projectstatus_controller.dart';
import '../widget/buttom.dart';

class ProjectTimelinePage extends StatelessWidget {
  final int projectId;
  const ProjectTimelinePage({Key? key, required this.projectId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProjectStatusController(projectId: projectId));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title:  Text('time line'.tr),
        backgroundColor: Colors.amber[600],
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.amber));
        }

        if (controller.phases.isEmpty) {
          return Center(child: Text(controller.errorMessage.value));
        }

        return ListView.builder(
          itemCount: controller.phases.length,
          padding: const EdgeInsets.all(16),
          itemBuilder: (context, index) {
            final phase = controller.phases[index];
            final isDone = phase.status == 'done';
            final isCurrent =
                !isDone && index == controller.currentPhaseIndex.value;

            Color iconColor = isDone
                ? const Color(0xFF66BB6A)
                : isCurrent
                ? Colors.amber[600]!
                : Colors.grey;

            IconData iconData = isDone
                ? Icons.check_circle
                : isCurrent
                ? Icons.flag_circle_rounded
                : Icons.radio_button_unchecked;

            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Icon(iconData, color: iconColor, size: 28),
                        if (index != controller.phases.length - 1)
                          Container(
                            width: 2,
                            height: 50,
                            color: Colors.grey[300],
                          ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Card(
                        color: isCurrent ? Colors.amber[100] : Colors.white,
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.apartment_rounded,
                                      size: 20, color: Colors.grey[800]),
                                  const SizedBox(width: 8),
                                  Text(
                                    phase.title,
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "📌 ${phase.tip}",
                                style: TextStyle(

                                    fontSize: 14, color: Colors.grey[800]),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "📝 ${phase.note}",
                                style: TextStyle(
                                    fontSize: 13, color: Colors.grey[700]),
                              ),
                              const SizedBox(height: 10),

                              // 📂 الملفات
                              if (phase.attachments.isNotEmpty)
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: phase.attachments.map((fileUrl) {
                                    final fileName = fileUrl.split('/').last;
                                    return ActionChip(
                                      label: Text("📂 $fileName",
                                          style: const TextStyle(
                                              color: Colors.black)),
                                      backgroundColor: Colors.amber[200],
                                      onPressed: () async {
                                        try {
                                          final response =
                                          await http.get(Uri.parse(fileUrl));
                                          if (response.statusCode == 200) {
                                            final bytes = response.bodyBytes;
                                            final dir =
                                            await getApplicationDocumentsDirectory();
                                            final filePath =
                                                "${dir.path}/$fileName";
                                            final file = await File(filePath)
                                                .writeAsBytes(bytes);
                                            await OpenFile.open(file.path);
                                          } else {
                                            Get.snackbar(
                                                "خطأ",
                                                "فشل تحميل الملف: ${response.statusCode}");
                                          }
                                        } catch (e) {
                                          Get.snackbar("خطأ",
                                              "لا يمكن تحميل أو فتح الملف: $e");
                                        }
                                      },
                                    );
                                  }).toList(),
                                )
                              else
                                Text('no files'.tr,
                                    style: TextStyle(
                                        fontSize: 13, color: Colors.grey)),

                            // 🔹 زر تشطيب المرحلة يظهر فقط للمراحل غير المكتملة
                              if (controller.isAdmin.value && isCurrent)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ButtonWidget(
                                      text: 'finishing'.tr,
                                      onTap: () =>
                                          controller.completePhase(index),
                                      backgroundColor: Colors.amber[600]!,
                                      icon: const Icon(Icons.check,
                                          size: 20, color: Colors.white),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            );
          },
        );
      }),
    );
  }
}