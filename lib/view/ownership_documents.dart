import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/ownership_documents_controller.dart';
import 'contract_sign_view.dart';

class OwnershipDocumentsView extends StatelessWidget {
  final controller = Get.put(OwnershipDocumentsController());
  final int projectId;
  OwnershipDocumentsView({Key? key, required this.projectId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFC107),
        title: Text(
          'sending ownership confirmation'.tr,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold,color: Colors.white),
        ),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
               Text(
                'please raise documents \n to prove the property ownership'.tr,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ...controller.documents.entries.map((entry) {
                return Obx(() {
                  final filePath = entry.value.value;
                  final uploading = controller.isUploading[entry.key]?.value ?? false;

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        filePath != null ? filePath.split('/').last : 'the attachment has not been attached'.tr,
                        style: TextStyle(color: filePath != null ? Colors.green : Colors.red),
                      ),
                      trailing: uploading
                          ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : IconButton(
                        icon: const Icon(Icons.attach_file, color: Colors.amber),
                        onPressed: () => controller.pickDocument(entry.key),
                      ),
                    ),
                  );
                });
              }).toList(),

              const SizedBox(height: 26),
              ElevatedButton(
                onPressed: () async {
                  await controller.sendDocuments(projectId);
                  // ✅ تمرير projectId عند الانتقال إلى الواجهة التالية
                  Get.to(() => ContractSignView(projectId: projectId),
                    transition: Transition.fade,
                    duration: const Duration(milliseconds: 1000),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFC107),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child:  Text('send documents'.tr),
              ),
            ],
          ),
        ),
      ),
    );
  }
}