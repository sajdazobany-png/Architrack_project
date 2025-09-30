import 'package:architrack/controller/Stripe_Controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

// class StripePaymentButton extends StatelessWidget {
//   final StripeController stripeController = Get.put(StripeController());

//   @override
//   Widget build(BuildContext context) {
//     return ElevatedButton(
//       onPressed: () async {
//         final url = await stripeController.createStripeUrl();
//         if (url != null) {
//           Get.to(() => StripeWebviewPage(url: url));
//         } else {
//           print('url=$url');
//           Get.snackbar('خطأ', 'فشل في جلب رابط الدفع');
//         }
//       },
//       child: Text('ادفع الآن'),
//     );
//   }
// }

class StripeWebviewPage extends StatelessWidget {
  final String url;

  StripeWebviewPage({required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('the payment'.tr),
      backgroundColor: Colors.amber[600],),
      body: InAppWebView(
        initialUrlRequest: URLRequest(url: WebUri(url)),
      ),
    );
  }
}
