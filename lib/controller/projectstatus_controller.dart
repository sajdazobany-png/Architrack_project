import 'package:architrack/model/subtype_model.dart';
import 'package:architrack/view/HomePage.dart';
import 'package:get/get.dart';
import '../services/api_service.dart';
import '../view/FurnitureCompany.dart';
import 'package:flutter/material.dart';

class ProjectStatusController extends GetxController {
  final int projectId;
  ProjectStatusController({required this.projectId});

  var currentPhaseIndex = 0.obs;
  var isAdmin = true.obs;
  var phases = <PhaseData>[].obs;
  var isLoading = true.obs;
  var errorMessage = ''.obs;

  final ApiService apiService = ApiService();

  @override
  void onInit() {
    super.onInit();
    fetchPhases();
  }

  Future<void> fetchPhases() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await apiService.post('/projects/phases', {
        'project_id': projectId,
      });

      print('Phases API Response: $response');

      if (response.containsKey('data')) {
        List<PhaseData> loadedPhases = [];
        for (var item in response['data']) {
          List<String> files = [];

          String? fileUrl = item['projectFile']?['file_url'];
          if (fileUrl != null) {
            if (fileUrl.startsWith('/')) {
              fileUrl = fileUrl.substring(1); // إزالة "/" الزايدة
            }
            files.add("https://brre1234-001-site1.qtempurl.com/$fileUrl");
          }

          loadedPhases.add(PhaseData(
            id: item['id'],
            title: item['status_label'] ?? item['name'].toString(),
            tip: item['description'] ?? '',
            note: 'المدة المتوقعة: ${item['expected_duration'].toString()} أيام',
            attachments: files,
            status: (item['approved_by_client'] == true)
                ? 'done'
                : (item['status'] ?? 'start'),
          ));
        }

        phases.assignAll(loadedPhases);

        // 🔹 تحديد المرحلة الحالية (أول مرحلة غير مكتملة)
        int notDoneIndex =
        loadedPhases.indexWhere((p) => p.status != 'done');
        if (notDoneIndex != -1) {
          currentPhaseIndex.value = notDoneIndex;
        } else {
          currentPhaseIndex.value = loadedPhases.length - 1; // الكل منجز
        }
      } else {
        errorMessage.value = 'لا توجد بيانات للمراحل';
      }
    } catch (e) {
      print('❌ Error fetching phases: $e');
      errorMessage.value = 'فشل في تحميل مراحل المشروع';
      Get.snackbar('خطأ', 'فشل في تحميل مراحل المشروع');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> completePhase(int index) async {
    final phase = phases[index];

    try {
      isLoading.value = true;

      final response = await apiService.post(
        '/project/phases/${phase.id}/approve',
        {},
      );

      if (response.containsKey('success') && response['success'] == true) {
        // تحديث الحالة محليًا
        phases[index].status = 'done';
        phases.refresh();

        if (index < phases.length - 1) {
          currentPhaseIndex.value++;
        } else {
          _showCompletionDialog();
        }

        Get.snackbar("نجاح", response['message'] ?? "تم تشطيب المرحلة بنجاح");
      } else {
        Get.snackbar("خطأ", response['message'] ?? "فشل في تشطيب المرحلة");
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل في الاتصال: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void _showCompletionDialog() {
    Get.defaultDialog(
      title: "تم إنجاز جميع المراحل!",
      middleText: "هل تود رؤية شركات أثاث مقترحة؟",
      textConfirm: "نعم",
      textCancel: "لاحقًا",
      confirmTextColor: Colors.white,
      onConfirm: () {
        Get.back();
        Get.to(() => FurnitureCompaniesPage());
      },
      onCancel: () => Get.offAll(() => HomePage()),
    );
  }
}