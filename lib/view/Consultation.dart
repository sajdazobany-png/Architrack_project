import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/Consultation_controller.dart';

class ConsultationPage extends StatelessWidget {
  final controller = Get.put(ConsultationController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.amber[50],
      appBar: AppBar(
        backgroundColor: Colors.amber[600],
        title: Text('request to consult'.tr),
        centerTitle: true,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
             
              Center(
                child: Column(
                  children: [
                    Icon(Icons.engineering, size: 64, color: Colors.amber[800]),
                    SizedBox(height: 8),
                    Text(
                      'the company for engineerinng consulting'.tr,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.brown[800],
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'experience exceeds 20 years in providing innovative solutions'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.brown[600],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30),

              
              Row(
                children: [
                  Icon(Icons.star, color: Colors.amber[700]),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'we are distinguished by accuracy and professionalism'.tr,
                      style: TextStyle(fontSize: 16, color: Colors.brown[700]),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.handshake, color: Colors.amber[700]),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'our relationship with customer is based on confidence'.tr,
                      style: TextStyle(fontSize: 16, color: Colors.brown[700]),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.lightbulb, color: Colors.amber[700]),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'we offer innovative consultations'.tr,
                      style: TextStyle(fontSize: 16, color: Colors.brown[700]),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 25),

   
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber[100],
                  borderRadius: BorderRadius.circular(12),
                ),

              ),
              SizedBox(height: 25),

             
              Text(
               'consultion title'.tr,
                style: TextStyle(
                    fontSize: 16,
                    color: Colors.brown[800],
                    fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 10),
              Obx(
                () => TextField(
                  onChanged: (value) => controller.consultationTitle.value = value,
                  controller: TextEditingController(text: controller.consultationTitle.value)
                    ..selection = TextSelection.fromPosition(
                      TextPosition(offset: controller.consultationTitle.value.length),
                    ),
                  decoration: InputDecoration(
                    hintText: 'the company for engineerinng consulting'.tr,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20),


              Text(
                'write your inquiry'.tr,
                style: TextStyle(
                    fontSize: 16,
                    color: Colors.brown[800],
                    fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 10),
              Obx(
                () => TextField(
                  onChanged: (value) => controller.consultationText.value = value,
                  controller: TextEditingController(text: controller.consultationText.value)
                    ..selection = TextSelection.fromPosition(
                      TextPosition(offset: controller.consultationText.value.length),
                    ),
                  maxLines: 6,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber[600],
                    padding: EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: controller.submitConsultation,
                  icon: Icon(Icons.send),
                  label: Text(
                   'send to consult'.tr,
                    style: TextStyle(fontSize: 17),
                  ),
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}