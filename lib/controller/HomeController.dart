import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/api_service.dart';

class HomeController extends GetxController {
  var pageIndex = 0.obs;
  final pageController = PageController(viewportFraction: 0.8);
  var isLoadingModels = false.obs;
  var availableModels = <Map<String, dynamic>>[].obs;


  var displayedProjects = <Map<String, dynamic>>[].obs;

  final ApiService _apiService = Get.find<ApiService>();  var currentPage = 0.obs;
  var searchQuery = ''.obs;
  var isLoading = false.obs;
  var hasError = false.obs;
  var errorMessage = ''.obs;



  var customerWarnings = <Map<String, dynamic>>[].obs;
  String userName = 'اسم المستخدم';


  Future<void> fetchdisplayedProjects() async {
    try {
      final response = await _apiService.get('/latest-works');
      print('📥 API Response Data: ${response['data']}');

      if (response['data'] != null) {
        final List data = response['data'] as List;

        displayedProjects.value = data.map((item) {
          return {
            'title': item['title'] ?? 'بدون عنوان',

            'image': item['image'] ?? '',
          };
        }).toList();
      }
    } catch (e) {
      print('❌ Failed to fetch latest works: $e');
    }
  }

  Future<void> fetchAvailableModels() async {
    isLoadingModels(true);
    try {

      final apiService = Get.find<ApiService>();


      final response = await apiService.get('/available-models');
      print("📤 modeles Response: $response");
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> modelsJson = response['data'];
        availableModels.assignAll(modelsJson.cast<Map<String, dynamic>>());

      } else {
        Get.snackbar(
          'خطأ',
          'فشل في استرجاع البيانات: ${response['message']}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.8),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ غير متوقع: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    } finally {
      isLoadingModels(false);
    }
  }

  Future<void> fetchCustomerWarnings() async {
    try {
      isLoading.value = true;
      hasError.value = false;

      final response = await _apiService.get('/client-warnings');

      print("📥 Warnings API Response: $response");

      if (response['data'] != null) {
        final List data = response['data'] as List;

        customerWarnings.value = data.map((item) {
          return {
            'name': item['client_name'] ?? 'غير معروف',
            'warning': item['subject'] ?? '',
            'image': item['client_image'] ?? 'https://via.placeholder.com/150',
            'date': item['created_at'] ?? '',
          };
        }).toList();
      } else {
        customerWarnings.clear();
      }
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'فشل في جلب التحذيرات: $e';
    } finally {
      isLoading.value = false;
    }
  }


  Future<void> addWarning(String warning) async {
    try {
      final response = await _apiService.post(
        '/client-warnings/store',
        {
          'subject': warning,
        },
      );

      print("📤 Add Warning Response: $response");

      if (response['success'] == true) {

        customerWarnings.insert(0, {
          'name': userName,
          'warning': warning,
          'date': DateTime.now().toIso8601String(),
        });

        Get.snackbar(
          'نجاح',
          'تمت إضافة التحذير بنجاح',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'خطأ',
          response['message'] ?? 'فشل في إضافة التحذير',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      print("❌ Error adding warning: $e");
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء إضافة التحذير',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }


  @override
  void onInit() {
    super.onInit();
    fetchdisplayedProjects();
    fetchAvailableModels();
    fetchCustomerWarnings();
  }
}
