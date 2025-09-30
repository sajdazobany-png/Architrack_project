import 'package:architrack/model/subtype_model.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';

class BuildingTypeController extends GetxController {
  final ApiService _apiService = ApiService();

 
  final RxInt selectedParentId = 0.obs;

  
  final RxBool isLoading = false.obs;

  final RxList<Subtype> subtypes = <Subtype>[].obs;

 
  final RxList<Subtype> filteredSubtypes = <Subtype>[].obs;

  final RxString selectedTypeName = ''.obs;


  void selectType(int id, String name) {
    selectedParentId.value = id;
    selectedTypeName.value = name;
  }

 
  Future<void> sendTypeAndNavigate(VoidCallback onSuccess) async {
    isLoading.value = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      print('token=$token');

      if (token == null || token.isEmpty) {
        throw Exception('التوكن غير موجود. يرجى تسجيل الدخول أولاً.');
      }

      final response = await _apiService.post(
        '/building-types',
        {
          'parent_id': selectedParentId.value,
        },
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        authRequired: true,
      );

      print('✅ تم إرسال نوع البناء: $response');
      onSuccess();
    } catch (e) {
      print('❌ خطأ في إرسال نوع البناء: $e');
      String errorMessage = 'فشل في إرسال نوع البناء';
      if (e is Exception) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      }
      Get.snackbar('خطأ', errorMessage,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[900],
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchSubtypes(int parentId) async {
    try {
      isLoading.value = true;

      final response = await _apiService.post(
        '/building-types',
        {'parent_id': parentId},
      );

      List<dynamic> data = response['data'] ?? [];

      subtypes.value = data.map((json) => Subtype.fromJson(json)).toList();
      filteredSubtypes.assignAll(subtypes);
    } catch (e) {
      print('❌ خطأ في جلب الأنواع الفرعية: $e');
      Get.snackbar('خطأ', 'فشل في جلب الأنواع الفرعية');
    } finally {
      isLoading.value = false;
    }
  }

  void filterSubtypes(String query) {
    if (query.isEmpty) {
      filteredSubtypes.assignAll(subtypes);
    } else {
      filteredSubtypes.assignAll(
        subtypes.where((s) =>
            s.title.toLowerCase().contains(query.toLowerCase()) ||
            s.description.toLowerCase().contains(query.toLowerCase())),
      );
    }
  }
}
