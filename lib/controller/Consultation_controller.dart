
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart';

import '../services/api_service.dart';
 // Adjust this import path as needed

class ConsultationController extends GetxController {
  final ApiService _apiService = ApiService();

  var consultationText = ''.obs;
  var consultationTitle = ''.obs; 

  void submitConsultation() async {
    if (consultationTitle.value.trim().isEmpty) {
      Get.snackbar("خطأ", "يرجى كتابة عنوان الاستشارة",
          backgroundColor: Colors.red[100],
          colorText: Colors.red[900],
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    if (consultationText.value.trim().isEmpty) {
      Get.snackbar("خطأ", "يرجى كتابة الاستشارة قبل الإرسال",
          backgroundColor: Colors.red[100],
          colorText: Colors.red[900],
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    Get.defaultDialog(
      title: "تأكيد الإرسال",
      middleText: "هل أنت متأكد أنك تريد إرسال هذه الاستشارة؟",
      textConfirm: "نعم",
      textCancel: "إلغاء",
      confirmTextColor: Colors.white,
      buttonColor: Colors.amber[600],
      onConfirm: () async {
        Get.back(); 
        try {
          await _apiService.post(
            '/consulting-requests/store',
            {
              'title': consultationTitle.value,
              'content': consultationText.value,
            },
          );
          print("تم استلام استشارتك بنجاح");
          Get.snackbar("تم الإرسال", "تم استلام استشارتك بنجاح",
              backgroundColor: Colors.green[100],
              colorText: Colors.green[900],
              snackPosition: SnackPosition.BOTTOM);
          consultationText.value = '';
          consultationTitle.value = '';
        } catch (e) {
          Get.snackbar("خطأ", "فشل إرسال الاستشارة: $e",
              backgroundColor: Colors.red[100],
              colorText: Colors.red[900],
              snackPosition: SnackPosition.BOTTOM);
        }
      },
    );
  }
}