import 'package:architrack/controller/ModificationsController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


class SendModificationPage extends StatelessWidget {
  final ModificationsController controller = Get.put(ModificationsController());

  
  final String phaseId;
  final String phaseTitle;
  


  SendModificationPage({super.key, required this.phaseId, required this.phaseTitle});

  final TextEditingController textController = TextEditingController();

  void _sendModification(BuildContext context) {
    final text = textController.text.trim();
    if (text.isEmpty) {
      Get.snackbar('خطأ', 'يرجى كتابة التعديل قبل الإرسال',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade300,
          colorText: Colors.white);
      return;
    }
    controller.sendModification(phaseId, text);
    textController.clear();
    Get.snackbar('نجاح', 'تم إرسال التعديل بنجاح',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('send amendment $phaseTitle'.tr),
        backgroundColor: Colors.amber[600],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'write you modifiend'.tr,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TextField(
                controller: textController,
                maxLines: null,
                expands: true,
                decoration: InputDecoration(
                  hintText: 'ex:design has been modified'.tr,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _sendModification(context),
              icon: const Icon(Icons.send),
              label:  Text('send amendment'.tr),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber[600],
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
