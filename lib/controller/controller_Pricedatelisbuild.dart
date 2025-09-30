
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/api_service.dart';

class PricingController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();


  final int? buildingTypeId;
  final List<Map<String, dynamic>> allSpecifications;


  RxDouble calculatedTotalPrice = 0.0.obs;

  PricingController({
    required this.buildingTypeId,
    required this.allSpecifications,
  }) {

    print('PricingController Initialized via Constructor:');
    print('  buildingTypeId received: $buildingTypeId');
    print('  allSpecifications received (count): ${allSpecifications.length}');

    _calculateTotalPrice();
  }

  @override
  void onInit() {
    super.onInit();

    print('PricingController onInit called (after constructor).');
  }


  void _calculateTotalPrice() {
    double total = 0.0;
    for (var spec in allSpecifications) {
      if (spec.containsKey('price') && spec['price'] is num) {
        total += (spec['price'] as num).toDouble();
      }
    }
    calculatedTotalPrice.value = total;
  }



  Future<void> submitAllSpecificationsToBackend() async {
    print('DEBUG: Before initial check. buildingTypeId: $buildingTypeId, allSpecifications isEmpty: ${allSpecifications.isEmpty}');

    if (buildingTypeId == null || allSpecifications.isEmpty) {
      print('DEBUG: Initial check failed. Showing "بيانات غير مكتملة" Snackbar.');
      Get.snackbar(
          'خطأ', 'بيانات غير مكتملة للإرسال. يرجى التأكد من اختيار المواصفات.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }

    print('Attempting to submit data...');

    try {

      final List<Map<String, dynamic>> filteredSpecifications = allSpecifications.where((spec) {

        if (spec.containsKey('inputType') && spec['inputType'] == 'dropdown') {
          return spec['value'] != null;
        }

        return true;
      }).toList();

      if (filteredSpecifications.isEmpty) {
        print('DEBUG: Filtered specifications list is empty.');
        Get.snackbar(
          'خطأ',
          'لم يتم اختيار أي مواصفات. يرجى اختيار مواصفات صالحة.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      final Map<String, dynamic> requestBody = {
        "buildingTypeId": buildingTypeId,
        "specifications": filteredSpecifications.map((spec) {
          Map<String, dynamic> specData = {
            "building_specification_id": spec['id'],
          };

          final bool isDropdown = spec.containsKey('inputType') && spec['inputType'] == 'dropdown';

          if (isDropdown) {
            specData["option_id"] = spec['value'].toString();
          } else {
            String valueAsString;
            if (spec['value'] == null) {
              valueAsString = '';
            } else if (spec['value'] is num) {
              valueAsString = spec['value'].toString();
            } else {
              valueAsString = spec['value'].toString();
            }
            specData["value"] = valueAsString;
          }

          return specData;
        }).toList(),
      };

      print('Final Data to be submitted to Backend: $requestBody');

      final response = await _apiService.post(
        '/projects/store',
        requestBody,
      );

      print('API Response received: $response');

      if (response != null && response['success'] == true) {
        print('Final Submission successful based on API response logic.');
        Get.snackbar('نجاح', 'تم إرسال جميع المواصفات بنجاح!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.shade300,
            colorText: Colors.white);
      } else {
        print('API response indicates failure or unexpected format: $response');
        Get.snackbar(
          'خطأ في الإرسال',
          'الخادم رفض الطلب أو الاستجابة غير متوقعة. يرجى مراجعة التفاصيل في سجل التطبيق.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('Caught an error during submission: $e');
      Get.snackbar(
        'خطأ في الإرسال النهائي',
        'فشل في إرسال جميع البيانات. يرجى المحاولة مرة أخرى.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade300,
        colorText: Colors.white,
      );
    }
  }



  @override
  void onClose() {
    super.onClose();
  }
}