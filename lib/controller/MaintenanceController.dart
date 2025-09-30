import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../services/api_service.dart';

class MaintenanceController extends GetxController {
  var requests = [].obs;
  var isLoading = false.obs;

  final ApiService _apiService = ApiService();

  @override
  void onInit() {
    fetchRequests();
    super.onInit();
  }

  /// جلب طلبات الصيانة
  Future<void> fetchRequests() async {
    try {
      isLoading(true);
      final response = await _apiService.get('/maintenance-requests');
      if (response != null && response is List) {
        requests.value = response as List;
      } else {
        Get.snackbar("خطأ", "تنسيق استجابة غير صحيح");
      }
    } catch (e) {
      Get.snackbar("خطأ", "مشكلة في الاتصال: $e");
    } finally {
      isLoading(false);
    }
  }

  /// إرسال طلب صيانة جديد
  Future<void> addRequest(int projectId, String title, String description) async {
    try {
      final response = await _apiService.post(
        '/maintenance-requests/store',
        {
          "project_id": projectId,
          "title": title,
          "description": description,
        },
      );

      // التأكد من أن الاستجابة تحتوي على بيانات الطلب الجديد
      if (response != null && response['data'] != null) {
        // إضافة الطلب الجديد إلى القائمة المحلية
        // يجب أن تكون بيانات الطلب الجديد بنفس تنسيق بيانات الطلبات الأخرى
        requests.insert(0, response['data']); // إضافة الطلب في بداية القائمة
        Get.snackbar("تم", "تم إرسال الطلب بنجاح");
      } else {
        Get.snackbar("خطأ", "فشل في إضافة الطلب.");
      }
    } catch (e) {
      Get.snackbar("خطأ", "$e");
    }
  }
}