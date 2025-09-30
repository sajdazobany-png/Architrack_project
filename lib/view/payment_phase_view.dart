import 'package:architrack/controller/payment_controller.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


class PaymentPhaseView extends StatelessWidget {

  final controller = Get.put(PaymentController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text("دفع مستحقات المرحلة")),
        backgroundColor: Color(0xFFFFC107),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.amber));

        }

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 70),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text("💼 المرحلة: ${controller.phaseName.value}", style: TextStyle(fontSize: 20)),
              SizedBox(height: 12),
              Text("💰 المبلغ المستحق: ${controller.amountDue.value.toStringAsFixed(0)} ريال",
                  style: TextStyle(fontSize: 20)),
              SizedBox(height: 30),
              Text(": اختر طريقة الدفع", style: TextStyle(color: Color(0xFFFFC107), fontSize: 22)),
              SizedBox(height: 15),
              Wrap(
                spacing: 10,
                children: [
                  ChoiceChip(
                    label: Text("تحويل بنكي"),
                    selected: controller.paymentMethod.value == "bank",
                    onSelected: (_) => controller.paymentMethod.value = "bank",
                  ),
                  ChoiceChip(
                    label: Text("STC Pay"),
                    selected: controller.paymentMethod.value == "stc",
                    onSelected: (_) => controller.paymentMethod.value = "stc",
                  ),
                  ChoiceChip(
                    label: Text("بطاقة"),
                    selected: controller.paymentMethod.value == "card",
                    onSelected: (_) => controller.paymentMethod.value = "card",
                  ),
                ],
              ),
              SizedBox(height: 20),
              Obx(() {
                if (controller.paymentMethod.value == "bank") {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("رقم الحساب: SA123456789..."),
                      SizedBox(height: 8),
                      ElevatedButton.icon(
                        icon: Icon(Icons.upload_file),
                        label: Text("رفع إيصال التحويل"),
                        onPressed: () async {
                          FilePickerResult? result = await FilePicker.platform.pickFiles();
                          if (result != null && result.files.single.path != null) {
                            controller.uploadedReceipt.value = true;
                            controller.selectedReceiptPath.value = result.files.single.path!;
                          }
                        },
                      ),
                      Obx(() => controller.selectedReceiptPath.value.isNotEmpty
                          ? Text("📎 تم اختيار الملف: ${controller.selectedReceiptPath.value.split('/').last}")
                          : SizedBox())
                    ],
                  );
                } else {
                  return Container();
                }
              }),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: controller.confirm,
                child: Text("تأكيد الدفع", style: TextStyle(color: Color(0xFFFFC107), fontSize: 20)),
              )
            ],
          ),
        );
      }),
      
    );
  }
}
