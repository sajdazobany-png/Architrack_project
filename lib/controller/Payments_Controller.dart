import 'package:get/get.dart';

import '../services/api_service.dart';

class PaymentsController extends GetxController {

  final ApiService _apiService = Get.find<ApiService>();

  var paymentHistory = <Map<String, dynamic>>[].obs;
  var isLoading = true.obs;
  var isError = false.obs;
  var selectedHistoryIndex = (-1).obs;

  @override
  void onInit() {
    super.onInit();
    fetchPaymentHistory();
  }

  Future<void> fetchPaymentHistory() async {
    isLoading.value = true;
    isError.value = false;
    try {
      final response = await _apiService.get('/stripe/my-payments');

      if (response.containsKey('data')) {
        final List<dynamic> data = response['data'];
        paymentHistory.assignAll(List<Map<String, dynamic>>.from(data));
      } else {
        throw Exception('هيكل الاستجابة غير صحيح: مفتاح "data" مفقود.');
      }

    } catch (e) {
      print("Error fetching payment history: $e");
      isError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  void selectHistory(int index) {
    selectedHistoryIndex.value =
    (selectedHistoryIndex.value == index) ? -1 : index;
  }
}