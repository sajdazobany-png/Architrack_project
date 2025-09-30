import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/api_service.dart';
import '../view/price_screen.dart';
import 'controller_Pricedatelisbuild.dart';

class ItemData {
  final int id;
  final String label;
  final IconData icon;
  final double? price;

  ItemData(this.id, this.label, this.icon, {this.price});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ItemData && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class SpecificationItem {
  final int id;
  final String nameAr;
  final String inputType;
  final double? price;
  final IconData itemIcon;
  final List<ItemData> options;

  RxBool isChecked;
  TextEditingController? textController;

  SpecificationItem({
    required this.id,
    required this.nameAr,
    required this.inputType,
    this.price,
    required this.itemIcon,
    this.options = const [],
    bool initialChecked = false,
  }) : isChecked = initialChecked.obs;

  TextEditingController getController() {
    if (textController == null) {
      textController = TextEditingController();
    }
    return textController!;
  }

  void disposeController() {
    textController?.dispose();
  }
}

class SpecificationCategory {
  final int id;
  final String nameAr;
  final String type;
  final List<SpecificationItem> items;

  SpecificationCategory({
    required this.id,
    required this.nameAr,
    required this.type,
    required this.items,
  });
}


class InternalSpecsController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  int? buildingTypeId;
  String? specType;
  List<Map<String, dynamic>> externalSpecifications = [];
  List<Map<String, dynamic>>? existingSpecs;

  RxList<SpecificationCategory> categories = <SpecificationCategory>[].obs;
  RxMap<int, Rx<ItemData?>> selectedDropdownValues = <int, Rx<ItemData?>>{}.obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      buildingTypeId = Get.arguments['buildingTypeId'];
      specType = Get.arguments['type'];

      if (Get.arguments['externalSpecs'] is List) {
        externalSpecifications = List<Map<String, dynamic>>.from(Get.arguments['externalSpecs']);
      }
      if (Get.arguments['existingSpecs'] is List) {
        existingSpecs = List<Map<String, dynamic>>.from(Get.arguments['existingSpecs']);
        print('Received existingSpecs for pre-filling (Internal): $existingSpecs');
      }
      print('Received buildingTypeId: $buildingTypeId, type: $specType');
      print('Received externalSpecs: $externalSpecifications');
    }
    fetchDataFromBackend();
  }

  Future<void> fetchDataFromBackend() async {
    isLoading.value = true;
    try {
      Map<String, dynamic> requestBody = {};
      if (buildingTypeId != null) {
        requestBody['building_type_id'] = buildingTypeId;
      }
      if (specType != null) {
        requestBody['type'] = specType;
      }

      final responseData = await _apiService.post(
        '/building-specifications',
        requestBody,
      );

      print('Full Backend Response (Internal): $responseData');

      if (responseData['success'] == true && responseData['data'] is List) {
        List<dynamic> data = responseData['data'];

        categories.clear();
        selectedDropdownValues.clear();

        for (var categoryJson in data) {
          List<SpecificationItem> currentCategoryItems = [];
          if (categoryJson['children'] is List) {
            for (var itemJson in categoryJson['children']) {
              int itemId = itemJson['id'] ?? 0;
              String nameAr = itemJson['name_ar'] ?? '';
              String inputType = itemJson['input_type'] ?? '';
              double? price = double.tryParse(itemJson['price']?.toString() ?? '');
              String? iconName = itemJson['icon'];
              IconData itemIcon = _getIconForString(iconName, nameAr);

              List<ItemData> itemOptions = [];

              if (inputType == 'dropdown' && itemJson['options'] is List && itemJson['options'].isNotEmpty) {
                for (var optionJson in itemJson['options']) {
                  double? optionPrice = double.tryParse(optionJson['price']?.toString() ?? '');
                  itemOptions.add(ItemData(
                    optionJson['id'] ?? 0,
                    optionJson['name_ar'] ?? '',
                    _getIconForString(optionJson['icon'], optionJson['name_ar']),
                    price: optionPrice,
                  ));
                }
              } else if (inputType == 'dropdown') {
                print('Warning: Dropdown "$nameAr" (ID: $itemId) has no options from backend. Will appear empty.');
              }

              SpecificationItem item = SpecificationItem(
                id: itemId,
                nameAr: nameAr,
                inputType: inputType,
                price: price,
                itemIcon: itemIcon,
                options: itemOptions,
              );

              currentCategoryItems.add(item);

              if (existingSpecs != null) {
                final existingSpec = existingSpecs!.firstWhereOrNull((s) => s['id'] == itemId);
                if (existingSpec != null) {
                  if (item.inputType == 'dropdown') {
                    final selectedOptionId = existingSpec['value'];
                    final preSelectedOption = item.options.firstWhereOrNull((opt) => opt.id == selectedOptionId);
                    if (preSelectedOption != null) {
                      selectedDropdownValues[itemId] = Rx<ItemData?>(preSelectedOption);
                    }
                  } else if (item.inputType == 'text') {
                    item.getController().text = existingSpec['value']?.toString() ?? '';
                  } else if (item.inputType == 'checkbox') {
                    item.isChecked.value = existingSpec['value'] == true;
                  }
                }
              }

              if (inputType == 'dropdown' && !selectedDropdownValues.containsKey(itemId)) {
                selectedDropdownValues[itemId] = Rx<ItemData?>(null);
              }
            }
          }

          categories.add(SpecificationCategory(
            id: categoryJson['id'] ?? 0,
            nameAr: categoryJson['name_ar'] ?? '',
            type: categoryJson['type'] ?? '',
            items: currentCategoryItems,
          ));
        }
      } else {
        print('Error: Invalid response format or success is false. Response: $responseData');
        Get.snackbar(
          'خطأ في البيانات',
          'هيكل البيانات المستلم من الخادم غير متوقع.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('Error fetching data from backend (Internal): $e');
      Get.snackbar(
        'خطأ في جلب البيانات',
        'فشل في جلب البيانات من الخادم. يرجى التأكد من اتصال الإنترنت وتسجيل الدخول.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  IconData _getIconForString(String? iconName, [String? nameArFallback]) {

    if (iconName != null && iconName.isNotEmpty) {
      switch (iconName) {
        case 'Icons.crop_square': return Icons.crop_square;
        case 'Icons.format_paint': return Icons.format_paint;
        case 'Icons.texture': return Icons.texture;
        case 'Icons.circle': return Icons.circle;
        case 'Icons.circle_outlined': return Icons.circle_outlined;
        case 'Icons.blur_on': return Icons.blur_on;
        case 'Icons.window': return Icons.window;
        case 'Icons.grid_view': return Icons.grid_view;
        case 'Icons.electrical_services': return Icons.electrical_services;
        case 'Icons.bolt': return Icons.bolt;
        case 'Icons.water': return Icons.water;
        case 'Icons.waves': return Icons.waves;
        case 'Icons.local_shipping': return Icons.local_shipping;
        case 'Icons.park': return Icons.park;
        case 'Icons.pool': return Icons.pool;
        case 'Icons.security': return Icons.security;
        case 'Icons.chair': return Icons.chair;
        case 'Icons.door_front_door': return Icons.door_front_door;
        case 'Icons.location_on': return Icons.location_on;
        case 'Icons.local_parking': return Icons.local_parking;
        case 'Icons.grass': return Icons.grass;
        case 'Icons.fence': return Icons.fence;
        case 'Icons.safety_check': return Icons.safety_check;
        case 'Icons.wifi': return Icons.wifi;
        case 'Icons.local_gas_station': return Icons.local_gas_station;
        case 'Icons.roofing': return Icons.roofing;
        case 'Icons.color_lens': return Icons.color_lens;
        case 'Icons.kitchen': return Icons.kitchen;
        case 'Icons.bathtub': return Icons.bathtub;
        case 'Icons.architecture': return Icons.architecture;
      }
    }

    if (nameArFallback != null && nameArFallback.isNotEmpty) {
      if (nameArFallback.contains('مداخل')) return Icons.door_front_door;
      if (nameArFallback.contains('موقع المدخل')) return Icons.location_on;
      if (nameArFallback.contains('حديقة')) return Icons.grass;
      if (nameArFallback.contains('مسبح')) return Icons.pool;
      if (nameArFallback.contains('مجلس')) return Icons.chair;
      if (nameArFallback.contains('سور')) return Icons.fence;
      if (nameArFallback.contains('حارس')) return Icons.security;
      if (nameArFallback.contains('كهرباء')) return Icons.electrical_services;
      if (nameArFallback.contains('ماء')) return Icons.water;
      if (nameArFallback.contains('صرف صحي')) return Icons.safety_check;
      if (nameArFallback.contains('إنترنت')) return Icons.wifi;
      if (nameArFallback.contains('غاز')) return Icons.local_gas_station;
      if (nameArFallback.contains('تشطيب')) return Icons.format_paint;
      if (nameArFallback.contains('واجهة')) return Icons.blur_on;
      if (nameArFallback.contains('نوافذ')) return Icons.window;
      if (nameArFallback.contains('سطح')) return Icons.roofing;
      if (nameArFallback.contains('نوع السطح')) return Icons.roofing;
      if (nameArFallback.contains('أنواع التشطيبات')) return Icons.format_paint;
      if (nameArFallback.contains('ألوان الواجهة')) return Icons.color_lens;
      if (nameArFallback.contains('أشكال النوافذ')) return Icons.window;
      if (nameArFallback.contains('أشكال السطح')) return Icons.roofing;
      if (nameArFallback.contains('حجر')) return Icons.architecture;
      if (nameArFallback.contains('رخام')) return Icons.texture;
      if (nameArFallback.contains('دهان')) return Icons.format_paint;
      if (nameArFallback.contains('غرف النوم')) return Icons.bed;
      if (nameArFallback.contains('الحمامات')) return Icons.bathtub;
      if (nameArFallback.contains('المطابخ')) return Icons.kitchen;
      if (nameArFallback.contains('المعيشة')) return Icons.room_outlined;
      if (nameArFallback.contains('الأرضيات')) return Icons.dashboard;
      if (nameArFallback.contains('الجدران')) return Icons.texture;
      if (nameArFallback.contains('الأسقف')) return Icons.roofing;
      if (nameArFallback.contains('الأبواب')) return Icons.door_front_door;
      if (nameArFallback.contains('تكييف')) return Icons.air;
      if (nameArFallback.contains('إنارة')) return Icons.lightbulb;
      if (nameArFallback.contains('تدفئة')) return Icons.thermostat;
    }
    return Icons.help_outline;
  }


  List<Map<String, dynamic>> collectInternalSpecifications() {
    final List<Map<String, dynamic>> specificationsList = [];

    for (var category in categories) {
      for (var item in category.items) {
        if (item.inputType == 'dropdown') {
          final selectedOption = selectedDropdownValues[item.id]?.value;
          specificationsList.add({
            "id": item.id,
            "name_ar": item.nameAr,
            "inputType": item.inputType,
            "value": selectedOption?.id,
            "price": selectedOption?.price,
            "type": "internal",
          });
        } else if (item.inputType == 'text') {
          specificationsList.add({
            "id": item.id,
            "name_ar": item.nameAr,
            "inputType": item.inputType,
            "value": item.getController().text,
            "price": item.price,
            "type": "internal",
          });
        } else if (item.inputType == 'checkbox') {
          specificationsList.add({
            "id": item.id,
            "name_ar": item.nameAr,
            "inputType": item.inputType,
            "value": item.isChecked.value,
            "price": item.price,
            "type": "internal",
          });
        }
      }
    }
    return specificationsList;
  }


  void navigateToPricingPage() {
    final List<Map<String, dynamic>> internalSpecsData = collectInternalSpecifications();

    final List<Map<String, dynamic>> combinedSpecs = [];
    if (existingSpecs != null && existingSpecs!.isNotEmpty) {
      for (var spec in existingSpecs!) {
        if (spec['type'] == 'external') {
          combinedSpecs.add(spec);
        }
      }
    } else {
      combinedSpecs.addAll(externalSpecifications);
    }
    combinedSpecs.addAll(internalSpecsData);

    print('DEBUG: Data being sent from InternalSpecsController to PriceScreen:');
    print('  buildingTypeId: $buildingTypeId');
    print('  combinedSpecifications count: ${combinedSpecs.length}');
    print('  combinedSpecifications (أول 5 عناصر للاختصار): ${combinedSpecs.take(5).toList()}');


    Get.put(PricingController(
      buildingTypeId: buildingTypeId,
      allSpecifications: combinedSpecs,
    ));

    Get.to(() => PriceScreen(), arguments: {
      'buildingTypeId': buildingTypeId,
      'combinedSpecifications': combinedSpecs,
    },
      transition: Transition.circularReveal,
      duration: const Duration(milliseconds: 2000),);
  }

  @override
  void onClose() {
    for (var category in categories) {
      for (var item in category.items) {
        if (item.inputType == 'text') {
          item.disposeController();
        }
      }
    }
    super.onClose();
  }
}