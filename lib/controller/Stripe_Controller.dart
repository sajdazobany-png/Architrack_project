import 'package:get/get.dart';
import 'package:architrack/services/api_service.dart';

class StripeController extends GetxController {
  final ApiService apiService = Get.find<ApiService>();

  Future<String?> createStripeUrl(dynamic projectId) async {
    try {
      final response = await apiService.get(
        '/stripe/checkout?project_id=$projectId', // تمرير المشروع للباكند
        authRequired: true,
      );

      print("Stripe API Response: $response");

      if (response.containsKey('payment_url')) {
        return response['payment_url'];
      } else if (response.containsKey('url')) {
        return response['url'];
      } else {
        print("لا يوجد رابط دفع في الاستجابة");
        return null;
      }
    } catch (e) {
      print('Stripe error: $e');
      return null;
    }
  }
}
