import 'package:get/get.dart';

class PaymentController extends GetxController {
  var isLoading = true.obs;
  var paymentMethod = ''.obs;
  var uploadedReceipt = false.obs;
  var selectedReceiptPath = ''.obs;


  var phaseId = ''.obs;
  var phaseName = ''.obs;
  var amountDue = 0.0.obs;

  Future<void> fetchPhaseData() async {
    await Future.delayed(Duration(seconds: 1));
    phaseId.value = "p123";
    phaseName.value = "التصميم الإنشائي";
    amountDue.value = 5000.0;
    isLoading.value = false;
  }

  Future<void> confirm() async {
    if (paymentMethod.isEmpty) {
      Get.snackbar("خطأ", "يرجى اختيار طريقة الدفع");
      return;
    }

    try {
      await Future.delayed(Duration(seconds: 1)); // محاكاة اتصال
      print("✅ تم الدفع للمرحلة ${phaseId.value} عبر ${paymentMethod.value}");
      if (selectedReceiptPath.value.isNotEmpty) {
        print("📎 تم رفع إيصال من المسار: ${selectedReceiptPath.value}");
      }
      Get.snackbar("تم", "تم تأكيد الدفع بنجاح");
    } catch (e) {
      Get.snackbar("خطأ", "فشل تأكيد الدفع");
    }
  }

  @override
  void onInit() {
    fetchPhaseData();
    super.onInit();
  }
}
