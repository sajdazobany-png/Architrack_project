import 'package:get/get.dart';
import '../services/api_service.dart';

class DetailsController extends GetxController {
  final ApiService _apiService = ApiService();

  var projectName = ''.obs;
  var projectPrice = ''.obs;
  var projectStartDate = ''.obs;
  var projectEndDate = ''.obs;
  var projectStatus = ''.obs;
  var mainBuildingType = ''.obs;
  var subBuildingType = ''.obs;

  var internalDetails = <String>[].obs;
  var externalDetails = <String>[].obs;
  var selectedTabIndex = 0.obs;

  /// غيرها حسب لغة التطبيق
  var isArabic = true.obs; // إذا false يصير English

  void selectTab(int index) {
    selectedTabIndex.value = index;
  }

  String _translateBool(String value) {
    if (isArabic.value) {
      return value.toLowerCase() == 'true' ? 'نعم' : 'لا';
    } else {
      return value.toLowerCase() == 'true' ? 'Yes' : 'No';
    }
  }

  void fetchProjectDetails(int projectId) async {
    try {
      final response = await _apiService.get('/projects/$projectId');
      print("📤 ProjectDetails Response: $response");

      if (response.containsKey('data')) {
        final projectData = response['data'];

        projectName.value = projectData['name'] ?? 'N/A';
        projectPrice.value = projectData['total_price'] != null
            ? '${projectData['total_price']} ريال'
            : 'N/A';
        projectStatus.value = projectData['status'] ?? 'N/A';

        if (projectData['building_type'] != null) {
          mainBuildingType.value =
              projectData['building_type']['parent']?['name_ar'] ?? 'N/A';
          subBuildingType.value =
              projectData['building_type']['name_ar'] ?? 'N/A';
        } else {
          mainBuildingType.value = 'N/A';
          subBuildingType.value = 'N/A';
        }

        projectStartDate.value = projectData['started_at'] != null
            ? projectData['started_at'].toString().split('T')[0]
            : 'N/A';
        projectEndDate.value = projectData['end_at'] != null
            ? projectData['end_at'].toString().split('T')[0]
            : 'N/A';

        // ✅ التفاصيل الداخلية
        final internalSpecs = (projectData['specifications'] as List)
            .where((spec) =>
        spec['building_specification']['type'] == 'interior')
            .map<String>((spec) {
          final name = spec['building_specification']['name_ar'].toString();
          String valueText = '';

          if (spec['uses_value'] == true) {
            final rawValue = spec['value']?.toString() ?? 'N/A';
            valueText = (rawValue == 'true' || rawValue == 'false')
                ? _translateBool(rawValue)
                : rawValue;
          } else if (spec['uses_option'] == true) {
            valueText = spec['option']?['name_ar']?.toString() ?? 'N/A';
          }

          return '$name: $valueText';
        }).toList();
        internalDetails.value = internalSpecs;

        final externalSpecs = (projectData['specifications'] as List)
            .where((spec) =>
        spec['building_specification']['type'] == 'exterior')
            .map<String>((spec) {
          final name = spec['building_specification']['name_ar'].toString();
          String valueText = '';

          if (spec['uses_value'] == true) {
            final rawValue = spec['value']?.toString() ?? 'N/A';
            valueText = (rawValue == 'true' || rawValue == 'false')
                ? _translateBool(rawValue)
                : rawValue;
          } else if (spec['uses_option'] == true) {
            valueText = spec['option']?['name_ar']?.toString() ?? 'N/A';
          }

          return '$name: $valueText';
        }).toList();
        externalDetails.value = externalSpecs;
      }
    } catch (e) {
      print('Error fetching project details: $e');
    }
  }
}
