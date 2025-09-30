import 'package:architrack/controller/contract_sign_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:signature/signature.dart';

import 'Projects.dart';

class ContractSignView extends StatelessWidget {
  final int projectId;

  ContractSignView({Key? key, required this.projectId}) : super(key: key);

  final Color mainColor = Color(0xFFFFC107);

  @override
  Widget build(BuildContext context) {

    final controller = Get.put(ContractSignController(projectId: projectId));
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text('signing nodes electronically'.tr),
        centerTitle: true,
        backgroundColor: mainColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Table(
                  border: TableBorder.all(color: Colors.black87, width: 1),
                  columnWidths: const {
                    0: FlexColumnWidth(1),
                    1: FlexColumnWidth(1),
                  },
                  children: [
                    TableRow(
                      decoration: BoxDecoration(color: Colors.grey.shade200),
                      children: [
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text(
                            'the first party'.tr,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text(
                            'the second party'.tr,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    TableRow(
                      children: [
                        infoCell('customer name'.tr, controller.clientName),
                        infoCell('company name'.tr, controller.companyName),
                      ],
                    ),
                    TableRow(
                      children: [
                        infoCell('place residence'.tr, controller.clientLocation),
                        infoCell('location'.tr, controller.companyLocation),
                      ],
                    ),
                    TableRow(
                      children: [
                        infoCell('phone number'.tr, controller.clientPhone),
                        infoCell('phone number'.tr, controller.companyPhone),
                      ],
                    ),
                    TableRow(
                      children: [
                        infoCell('real estate site'.tr, controller.propertyLocation),
                        SizedBox.shrink(),
                      ],
                    ),
                    TableRow(
                      children: [
                        infoCell('types of construction'.tr, controller.propertyType),
                        SizedBox.shrink(),
                      ],
                    ),
                    TableRow(
                      children: [
                        infoCell( 'real estate'.tr, controller.propertyArea),
                        SizedBox.shrink(),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Obx(
                      () => Checkbox(
                    value: controller.agreed.value,
                    onChanged: (bool? newValue) {
                      controller.agreed.value = newValue!;
                    },
                    activeColor: mainColor,
                  ),
                ),
                Text('i agree on the contract'.tr),
              ],
            ),
            SizedBox(height: 20),
            Container(
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Stack(
                children: [
                  Signature(
                    controller: controller.signatureController,
                    backgroundColor: Colors.white,
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton(
                      icon: Icon(Icons.clear, color: Colors.red),
                      onPressed: () {
                        controller.clearSignature();
                      },
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child:ElevatedButton(
    onPressed: () {
    controller.submitContract();
    Get.off(() => ProjectsPage());
    },
    style: ElevatedButton.styleFrom(
    backgroundColor: mainColor,
    padding: EdgeInsets.symmetric(vertical: 16),
    shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
    ),
    ),
    child: Text(
      'confirm and signature'.tr,
    style: TextStyle(fontSize: 18, color: Colors.white),
    ),
    ),

    ),
          ],
        ),
      ),
    );
  }

  Widget infoCell(String label, RxString value) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Obx(() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$label:",
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 2),
          Text(
            value.value,
            style: TextStyle(color: Colors.black87),
          ),
        ],
      )),
    );
  }
}