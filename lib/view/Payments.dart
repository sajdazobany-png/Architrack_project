import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/Payments_Controller.dart';

class PaymentsScreen extends StatefulWidget {
  PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> with TickerProviderStateMixin {
  final PaymentsController controller = Get.put(PaymentsController());

  final Color? primaryYellow = Colors.amber[600];
  final Color primaryGrey = Colors.grey.shade800;

  List<AnimationController> _controllers = [];
  List<Animation<Offset>> _slideAnimations = [];
  List<Animation<double>> _fadeAnimations = [];

  @override
  void initState() {
    super.initState();
    ever(controller.paymentHistory, (_) => _initAnimations());
    if (controller.paymentHistory.isNotEmpty) {
      _initAnimations();
    }
  }

  void _initAnimations() {
    _disposeAnimations();

    _controllers = [];
    _slideAnimations = [];
    _fadeAnimations = [];

    final payments = controller.paymentHistory;
    for (int i = 0; i < payments.length; i++) {
      final animationController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 500),
      );

      final slideAnimation = Tween<Offset>(
        begin: const Offset(0, 0.2),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: animationController,
        curve: Interval(i * 0.1, 1.0, curve: Curves.easeOut),
      ));

      final fadeAnimation = Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: animationController,
        curve: Interval(i * 0.1, 1.0, curve: Curves.easeIn),
      ));

      _controllers.add(animationController);
      _slideAnimations.add(slideAnimation);
      _fadeAnimations.add(fadeAnimation);

      Future.delayed(Duration(milliseconds: 50 * i), () {
        if (mounted) animationController.forward();
      });
    }
  }

  void _disposeAnimations() {
    for (var controller in _controllers) {
      controller.dispose();
    }
  }

  @override
  void dispose() {
    _disposeAnimations();
    super.dispose();
  }

  Future<void> _refresh() async {
    await controller.fetchPaymentHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('payments'.tr),
        centerTitle: true,
        backgroundColor: Colors.amber[600],
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.amber));
        }
        if (controller.isError.value) {
          return const Center(
              child: Text('حدث خطأ في جلب البيانات.',
                  style: TextStyle(color: Colors.red)));
        }

        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.paymentHistory.length,
            itemBuilder: (context, index) {
              final payment = controller.paymentHistory[index];
              final isSelected = controller.selectedHistoryIndex.value == index;

              if (_controllers.length != controller.paymentHistory.length) {
                _initAnimations();
                return Container();
              }

              final amount = payment["amount"]?.toString() ?? 'N/A';
              final status = payment["status"] ?? 'N/A';
              final createdAt = payment["created_at"]?.toString() ?? 'N/A';

              return AnimatedBuilder(
                animation: _controllers[index],
                builder: (context, child) {
                  return SlideTransition(
                    position: _slideAnimations[index],
                    child: FadeTransition(
                      opacity: _fadeAnimations[index],
                      child: _buildPaymentCard(payment, isSelected, index),
                    ),
                  );
                },
              );
            },
          ),
        );
      }),
      backgroundColor: Colors.white,
    );
  }

  Widget _buildPaymentCard(Map<String, dynamic> payment, bool isSelected, int index) {
    final amount = payment["amount"]?.toString() ?? 'N/A';
    final status = payment["status"] ?? 'N/A';
    final createdAt = payment["created_at"]?.toString() ?? 'N/A';

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Column(
        children: [
          ListTile(
            leading: Icon(
                status == "paid" ? Icons.check_circle : Icons.hourglass_empty,
                color: status == "paid" ? Colors.green : Colors.yellow,
                size: 30),
            title: Text('pay $amount s.y'.tr,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: primaryGrey,
                    fontSize: 16)),
            subtitle: Text(
                'status ${status == "paid" ? 'paid'.tr : 'waiting payment'.tr}',
                style: TextStyle(color: primaryGrey, fontSize: 14)),
            trailing: Text(createdAt.split('T')[0],
                style: TextStyle(color: primaryGrey, fontSize: 14)),
            onTap: () => controller.selectHistory(index),
          ),
          if (isSelected)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Text(
                'تفاصيل الدفع:\nالمبلغ: $amount ر.س\nالحالة: ${status == "paid" ? 'paid'.tr : 'waiting payment'.tr}\nالتاريخ: ${createdAt.split('T')[0]}.',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
              ),
            ),
        ],
      ),
    );
  }
}
