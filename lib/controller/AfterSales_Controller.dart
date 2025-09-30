import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

enum RequestStatus { pending, accepted, completed }

class MaintenanceRequest {
  final String date;
  final String note;
  RequestStatus status;

  MaintenanceRequest({
    required this.date,
    required this.note,
    this.status = RequestStatus.pending,
  });
}

class AfterSalesController extends GetxController {
  DateTime deliveryDate = DateTime(2025, 6, 1);

  var requests = <MaintenanceRequest>[].obs;

  int get remainingDays {
    final endDate = deliveryDate.add(const Duration(days: 30));
    return endDate.difference(DateTime.now()).inDays.clamp(0, 30);
  }

  void openMaintenanceForm() {
    Get.defaultDialog(
      title: "طلب صيانة",
      content: MaintenanceForm(onSubmit: (note) {
        if (note.trim().isEmpty) {
          Get.snackbar("خطأ", "يرجى كتابة وصف المشكلة");
          return;
        }
        requests.add(MaintenanceRequest(
          date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
          note: note,
          status: RequestStatus.pending,
        ));
        Get.back();
      }),
    );
  }

  String getStatusText(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return "قيد المعالجة";
      case RequestStatus.accepted:
        return "مقبول";
      case RequestStatus.completed:
        return "منتهي";
    }
  }

  Color getStatusColor(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return Colors.orange;
      case RequestStatus.accepted:
        return Colors.yellow[700]!;
      case RequestStatus.completed:
        return Colors.green;
    }
  }

  void changeStatus(int index, RequestStatus newStatus) {
    requests[index].status = newStatus;
    requests.refresh();
  }
}

class MaintenanceForm extends StatefulWidget {
  final void Function(String note) onSubmit;
  const MaintenanceForm({super.key, required this.onSubmit});

  @override
  State<MaintenanceForm> createState() => _MaintenanceFormState();
}

class _MaintenanceFormState extends State<MaintenanceForm> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _controller,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: "وصف المشكلة",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () => widget.onSubmit(_controller.text),
          child: const Text("إرسال الطلب"),
        )
      ],
    );
  }
}
