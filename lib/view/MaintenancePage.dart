import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/MaintenanceController.dart';

class MaintenancePage extends StatelessWidget {
  final int projectId;
  final MaintenanceController controller = Get.put(MaintenanceController());

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  MaintenancePage({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    controller.fetchRequests();

    return Scaffold(
      appBar: AppBar(
        title: Text('Maintenance - Project $projectId'.tr, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.amber[600],
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView( // Add SingleChildScrollView here
        child: Container(
          color: Colors.grey[200],
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.0),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        'Create a New Request'.tr,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber[700],
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: 'Request Title'.tr,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                          prefixIcon: const Icon(Icons.title, color: Colors.amber),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _descController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          labelText: 'Description (Optional)'.tr,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                          prefixIcon: const Icon(Icons.description, color: Colors.amber),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () {
                          controller.addRequest(
                            projectId,
                            _titleController.text,
                            _descController.text,
                          );
                          _titleController.clear();
                          _descController.clear();
                        },
                        icon: const Icon(Icons.send, color: Colors.white),
                        label:  Text(
                          'Submit Request'.tr,
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber[600],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          elevation: 5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Recent Maintenance Requests',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 10),
              // Note: The Expanded widget is removed here
              // The ListView.builder must be inside the scrollable view directly.
              Obx(() {
                if (controller.isLoading.value) {
                  return Center(child: CircularProgressIndicator(color: Colors.amber[600]));
                }
                if (controller.requests.isEmpty) {
                  return const Center(
                    child: Text(
                      "No maintenance requests yet",
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true, // Use shrinkWrap to allow ListView to be inside a SingleChildScrollView
                  physics: const NeverScrollableScrollPhysics(), // Disable ListView's own scrolling
                  itemCount: controller.requests.length,
                  itemBuilder: (context, index) {
                    final item = controller.requests[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                        leading: Icon(Icons.build, color: Colors.brown[600], size: 30),
                        title: Text(
                          item['title'] ?? 'No Title',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          item['description'] ?? 'No Description',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      ),
                    );
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}