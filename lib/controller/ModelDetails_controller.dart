import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/api_service.dart';


class ModelDetailsController extends GetxController {

  final ApiService _apiService = Get.find<ApiService>();

  var modelName = ''.obs;
  var modelDescription = ''.obs;
  var modelImages = <String>[].obs;
  var specifications = <String, String>{}.obs;

  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var isOrdering = false.obs; // حالة جديدة للتحميل عند الطلب

  int? modelId; // متغير لتخزين معرف النموذج

  @override
  void onInit() {
    super.onInit();
    var args = Get.arguments;
    if (args is Map && args.containsKey('id')) {
      var id = args['id'];
      if (id is int) {
        modelId = id;
        fetchModelDetails(modelId!);
      } else {
        errorMessage.value = 'معرف النموذج غير صالح.';
      }
    } else {
      errorMessage.value = 'معرف النموذج مفقود.';
    }
  }
  Future<void> fetchModelDetails(int id) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _apiService.get('/available-models/$id');
      print('🔎 API response: $response');

      if (response['success'] == true && response['data'] != null) {
        final data = response['data'];

        // الاسم والوصف
        modelName.value = data['name'] ?? data['title'] ?? 'اسم النموذج غير متوفر';
        modelDescription.value = data['description'] ?? 'لا يوجد وصف متاح.';

        // الصور
        if (data['images'] is List && (data['images'] as List).isNotEmpty) {
          modelImages.value = (data['images'] as List)
              .where((imagePath) => imagePath != null && imagePath.toString().isNotEmpty)
              .map((imagePath) => 'https://brre1234-001-site1.qtempurl.com/$imagePath')
              .toList()
              .cast<String>();
        } else if (data['primary_image'] != null && data['primary_image'].toString().isNotEmpty) {
          modelImages.value = [
            'https://brre1234-001-site1.qtempurl.com/${data['primary_image']}'
          ];
        } else if (data['image'] != null && data['image'].toString().isNotEmpty) {
          modelImages.value = [data['image']];
        } else {
          modelImages.value = [];
        }

        // المواصفات
        Map<String, String> fetchedSpecs = {};
        if (data['buildingSpecifications'] is List) {
          for (var spec in data['buildingSpecifications']) {
            String name = spec['name_ar'] ?? spec['name_en'] ?? 'مواصفة';
            dynamic value = spec['value'];
            dynamic option = spec['option'];

            String displayValue = '';

            if (value == null || (value is String && value.trim().isEmpty)) {
              // إذا ما في قيمة بس في option
              if (option != null && (option['name_ar'] != null || option['name_en'] != null)) {
                displayValue = option['name_ar'] ?? option['name_en'];
              } else {
                displayValue = 'غير محدد';
              }
            } else if (value.toString() == "1") {
              displayValue = 'متوفر';
            } else if (value.toString() == "0") {
              displayValue = 'غير متوفر';
            } else {
              displayValue = value.toString();
            }

            fetchedSpecs[name] = displayValue;
          }
        }
        specifications.value = fetchedSpecs;
      } else {
        errorMessage.value = response['message'] ?? 'فشل في تحميل تفاصيل النموذج.';
      }
    } catch (e) {
      errorMessage.value = 'حدث خطأ. يرجى المحاولة مرة أخرى لاحقاً.';
      print('❌ fetchModelDetails error: $e');
    } finally {
      isLoading.value = false;
    }
  }




  // الدالة الجديدة لطلب النموذج
  Future<void> orderModel() async {
    if (modelId == null) {
      Get.snackbar('خطأ', 'لا يمكن إرسال الطلب. معرف النموذج غير موجود.',
          backgroundColor: Colors.red.shade200, colorText: Colors.black);
      return;
    }

    try {
      isOrdering.value = true; // تفعيل حالة التحميل للطلب
      final response = await _apiService.post('/available-models/request/$modelId', {});

      if (response['success'] == true) {
        Get.snackbar(
          'تم طلب النموذج',
          response['message'] ?? 'سيتم التواصل معك بخصوص تفاصيل طلبك.',
          backgroundColor: Colors.green.shade200,
          colorText: Colors.black,
        );
      } else {
        Get.snackbar(
          'فشل الطلب',
          response['message'] ?? 'حدث خطأ أثناء إرسال طلبك. يرجى المحاولة مرة أخرى.',
          backgroundColor: Colors.red.shade200,
          colorText: Colors.black,
        );
      }
    } catch (e) {
      Get.snackbar(
        'خطأ في الاتصال',
        'لا يمكن التواصل مع الخادم. يرجى التحقق من اتصالك بالإنترنت.',
        backgroundColor: Colors.red.shade200,
        colorText: Colors.black,
      );
    } finally {
      isOrdering.value = false; // إيقاف حالة التحميل
    }
  }
}