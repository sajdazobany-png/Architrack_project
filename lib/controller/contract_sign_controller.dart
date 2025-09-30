
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:signature/signature.dart';
import 'package:architrack/services/api_service.dart';
import 'dart:typed_data';
import 'dart:convert';

class ContractSignController extends GetxController {
  final int projectId;
  ContractSignController({required this.projectId});

  var agreed = false.obs;
  final signatureController = SignatureController(
    penStrokeWidth: 2,
    penColor: Colors.black,
  );
  final ApiService _apiService = ApiService();


  var clientName = "جار التحميل...".obs;
  var clientLocation = "".obs;
  var clientPhone = "".obs;
  var propertyLocation = "".obs;
  var propertyType = "".obs;
  var propertyArea = "".obs;
  var companyName = "".obs;
  var companyLocation = "".obs;
  var companyPhone = "".obs;

  // 👇 متغير جديد لتخزين contractId من السيرفر
  var contractId = 0.obs;

  bool get hasSignature => signatureController.isNotEmpty;

  void clearSignature() {
    signatureController.clear();
  }


  Future<void> sendSignature() async {
    try {
      final Uint8List? signatureImage = await signatureController.toPngBytes();
      if (signatureImage == null) {
        throw Exception("فشل في الحصول على التوقيع.");
      }

      String signatureBase64 = base64Encode(signatureImage);

      // 👇 استخدام contractId بدل projectId
      final Map<String, dynamic> data = {
        'contract_id': contractId.value,
        'signature': signatureBase64,
      };

      final response = await _apiService.post('/contracts/sign', data);
      print("Contract Data Response: $response");

      if (response['success'] == true) {
        Get.snackbar("نجاح", "تم توقيع العقد بنجاح");
      } else {
        throw Exception(response['message'] ?? 'فشل في توقيع العقد.');
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل في إرسال التوقيع: ${e.toString()}");
    }
  }


  Future<void> submitContract() async {
    if (!agreed.value) {
      Get.snackbar("خطأ", "يجب الموافقة على بنود العقد أولاً");
      return;
    }

    if (!hasSignature) {
      Get.snackbar("خطأ", "يجب توقيع العقد أولاً");
      return;
    }

    if (contractId.value == 0) {
      Get.snackbar("خطأ", "لم يتم العثور على العقد المرتبط بالمشروع");
      return;
    }

    await sendSignature();
  }

  Future<void> fetchContractData(String projectId) async {
    try {
      final response = await _apiService.get('/contracts/project/$projectId');
      if (response['success']) {
        final data = response['data'];

        contractId.value = data['id'] ?? 0;

        clientName.value = data['client_name'] ?? 'غير متوفر';
        clientLocation.value = data['client_address'] ?? 'غير متوفر';
        clientPhone.value = data['client_phone'] ?? 'غير متوفر';
        propertyLocation.value = data['project_address'] ?? 'غير متوفر';
        propertyType.value = data['project_building_type'] ?? 'غير متوفر';
        propertyArea.value = data['project_area'] ?? 'غير متوفر';
        companyName.value = data['contract_company_name'] ?? 'غير متوفر';
        companyLocation.value = data['company_address'] ?? 'غير متوفر';
        companyPhone.value = data['company_phone'] ?? 'غير متوفر';

        Get.snackbar("نجاح", "تم تحميل بيانات العقد بنجاح");
      } else {
        throw Exception('فشل في تحميل البيانات');
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل في جلب بيانات العقد: ${e.toString()}");
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchContractData(projectId.toString());
  }

  @override
  void onClose() {
    signatureController.dispose();
    super.onClose();
  }
}
