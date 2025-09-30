import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/DetiailsShow_controller.dart';
import 'ownership_documents.dart';
import 'projectstatus.dart';

class DetailsScreen extends StatefulWidget {
  final String projectStatus;
  final int projectId;

  const DetailsScreen({
    super.key,
    required this.projectStatus,
    required this.projectId,
  });

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen>
    with SingleTickerProviderStateMixin {
  final controller = Get.put(DetailsController());
  final Color accentColor = Colors.amber[600]!;

  late AnimationController _animController;

  // Slide + Scale + Rotation
  late Animation<Offset> _projectNameAnim,
      _mainTypeAnim,
      _subTypeAnim,
      _priceAnim,
      _startAnim,
      _endAnim,
      _statusAnim;

  late Animation<double> _projectNameScale,
      _mainTypeScale,
      _subTypeScale,
      _priceScale,
      _startScale,
      _endScale,
      _statusScale;

  late Animation<double> _projectNameRot,
      _mainTypeRot,
      _subTypeRot,
      _priceRot,
      _startRot,
      _endRot,
      _statusRot;

  @override
  void initState() {
    super.initState();
    controller.fetchProjectDetails(widget.projectId);

    _animController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 3500));

    // Slide animations
    _projectNameAnim =
        Tween<Offset>(begin: const Offset(0, -1.5), end: Offset.zero).animate(
            CurvedAnimation(parent: _animController, curve: const Interval(0.0, 0.2, curve: Curves.easeOutCubic)));
    _mainTypeAnim =
        Tween<Offset>(begin: const Offset(-1.5, 0), end: Offset.zero).animate(
            CurvedAnimation(parent: _animController, curve: const Interval(0.2, 0.4, curve: Curves.easeOutCubic)));
    _subTypeAnim =
        Tween<Offset>(begin: const Offset(1.5, 0), end: Offset.zero).animate(
            CurvedAnimation(parent: _animController, curve: const Interval(0.25, 0.45, curve: Curves.easeOutCubic)));
    _priceAnim =
        Tween<Offset>(begin: const Offset(0, 1.5), end: Offset.zero).animate(
            CurvedAnimation(parent: _animController, curve: const Interval(0.4, 0.55, curve: Curves.easeOutCubic)));
    _startAnim =
        Tween<Offset>(begin: const Offset(0, 1.2), end: Offset.zero).animate(
            CurvedAnimation(parent: _animController, curve: const Interval(0.45, 0.6, curve: Curves.easeOutCubic)));
    _endAnim =
        Tween<Offset>(begin: const Offset(-1.2, 0), end: Offset.zero).animate(
            CurvedAnimation(parent: _animController, curve: const Interval(0.6, 0.75, curve: Curves.easeOutCubic)));
    _statusAnim =
        Tween<Offset>(begin: const Offset(1.2, 0), end: Offset.zero).animate(
            CurvedAnimation(parent: _animController, curve: const Interval(0.65, 0.8, curve: Curves.easeOutCubic)));

    // Scale animations
    _projectNameScale =
        Tween<double>(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: const Interval(0.0, 0.2, curve: Curves.easeOutCubic)));
    _mainTypeScale =
        Tween<double>(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: const Interval(0.2, 0.4, curve: Curves.easeOutCubic)));
    _subTypeScale =
        Tween<double>(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: const Interval(0.25, 0.45, curve: Curves.easeOutCubic)));
    _priceScale =
        Tween<double>(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: const Interval(0.4, 0.55, curve: Curves.easeOutCubic)));
    _startScale =
        Tween<double>(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: const Interval(0.45, 0.6, curve: Curves.easeOutCubic)));
    _endScale =
        Tween<double>(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: const Interval(0.6, 0.75, curve: Curves.easeOutCubic)));
    _statusScale =
        Tween<double>(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: const Interval(0.65, 0.8, curve: Curves.easeOutCubic)));

    // Rotation animations
    _projectNameRot = Tween<double>(begin: -0.2, end: 0).animate(_animController);
    _mainTypeRot = Tween<double>(begin: 0.2, end: 0).animate(_animController);
    _subTypeRot = Tween<double>(begin: -0.15, end: 0).animate(_animController);
    _priceRot = Tween<double>(begin: 0.15, end: 0).animate(_animController);
    _startRot = Tween<double>(begin: -0.1, end: 0).animate(_animController);
    _endRot = Tween<double>(begin: 0.1, end: 0).animate(_animController);
    _statusRot = Tween<double>(begin: -0.05, end: 0).animate(_animController);

    Future.delayed(const Duration(milliseconds: 300), () {
      _animController.forward();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.amber.shade600, Colors.amber.shade400],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title:  Text('project details'.tr, style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.projectName.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Colors.amber));
        }
        return SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 16),
                      _buildTabSelector(),
                      const SizedBox(height: 16),
                      _buildAnimatedDetailsList(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: _buildBottomButtons(),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        _buildAnimatedCard(
          child: Text(controller.projectName.value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center),
          offsetAnim: _projectNameAnim,
          scaleAnim: _projectNameScale,
          rotAnim: _projectNameRot,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildAnimatedCard(
                child: _buildSmallTypeCard(Icons.apartment, 'main'.tr, controller.mainBuildingType.value),
                offsetAnim: _mainTypeAnim,
                scaleAnim: _mainTypeScale,
                rotAnim: _mainTypeRot,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildAnimatedCard(
                child: _buildSmallTypeCard(Icons.category, 'subtitle'.tr, controller.subBuildingType.value),
                offsetAnim: _subTypeAnim,
                scaleAnim: _subTypeScale,
                rotAnim: _subTypeRot,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildAnimatedCard(
                child: _infoCard(Icons.attach_money, 'price'.tr, controller.projectPrice.value),
                offsetAnim: _priceAnim,
                scaleAnim: _priceScale,
                rotAnim: _priceRot,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildAnimatedCard(
                child: _infoCard(Icons.calendar_today, 'the beginning'.tr, controller.projectStartDate.value),
                offsetAnim: _startAnim,
                scaleAnim: _startScale,
                rotAnim: _startRot,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildAnimatedCard(
                child: _infoCard(Icons.calendar_month, 'the end'.tr, controller.projectEndDate.value),
                offsetAnim: _endAnim,
                scaleAnim: _endScale,
                rotAnim: _endRot,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildAnimatedCard(
                child: _statusCard(),
                offsetAnim: _statusAnim,
                scaleAnim: _statusScale,
                rotAnim: _statusRot,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAnimatedCard({
    required Widget child,
    required Animation<Offset> offsetAnim,
    required Animation<double> scaleAnim,
    required Animation<double> rotAnim,
  }) {
    return SlideTransition(
      position: offsetAnim,
      child: ScaleTransition(
        scale: scaleAnim,
        child: RotationTransition(
          turns: rotAnim,
          child: FadeTransition(opacity: scaleAnim, child: child),
        ),
      ),
    );
  }

  Widget _buildSmallTypeCard(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.amber[700]),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoCard(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 6, offset: const Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: accentColor, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusCard() {
    final statusText =
    controller.projectStatus.value == 'approved' ? 'acceptable'.tr : 'waiting'.tr;
    final statusColor =
    controller.projectStatus.value == 'approved' ? Colors.green : Colors.orange;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: [statusColor.withOpacity(0.1), statusColor.withOpacity(0.2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: statusColor.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
            child: const Icon(Icons.flag, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
              child: Text(statusText,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: statusColor))),
        ],
      ),
    );
  }

  Widget _buildTabSelector() {
    return Obx(() {
      final index = controller.selectedTabIndex.value;
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildTabButton('inter detail'.tr, Icons.home, 0, isSelected: index == 0),
          const SizedBox(width: 12),
          _buildTabButton('ext details'.tr, Icons.park, 1, isSelected: index == 1),
        ],
      );
    });
  }

  Widget _buildTabButton(String label, IconData icon, int index, {required bool isSelected}) {
    return ElevatedButton.icon(
      onPressed: () => controller.selectTab(index),
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontSize: 15)),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? accentColor : Colors.grey.shade200,
        foregroundColor: isSelected ? Colors.white : Colors.black87,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: isSelected ? 5 : 0,
      ),
    );
  }

  Widget _buildAnimatedDetailsList() {
    return Obx(() {
      final isInternal = controller.selectedTabIndex.value == 0;
      final details = isInternal ? controller.internalDetails : controller.externalDetails;

      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        transitionBuilder: (child, animation) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(0.3, 0), end: Offset.zero).animate(animation),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: ListView.builder(
          key: ValueKey(controller.selectedTabIndex.value),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
          itemCount: details.length,
          itemBuilder: (_, i) {
            return TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: Duration(milliseconds: 500 + i * 150),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(offset: Offset(0, (1 - value) * 20), child: child),
                );
              },
              child: Card(
                elevation: 6,
                shadowColor: accentColor.withOpacity(0.3),
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: ListTile(
                  leading: Icon(Icons.check_circle_outline, color: accentColor),
                  title: Text(details[i], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildBottomButtons() {
    final String status = controller.projectStatus.value;
    final bool isApproved = status == 'approved';
    final bool isInProgress = status == 'in_progress';

    return Row(
      children: [
        if (isInProgress || status == 'done')
          Expanded(
            child: _buildActionButton(
              icon: Icons.timeline,
              label: 'show stages'.tr,
              onPressed: () {
                Get.to(
                      () => ProjectTimelinePage(projectId: widget.projectId),
                  transition: Transition.fade,
                  duration: const Duration(milliseconds: 1000),
                );
              },
            ),
          ),
        if (isInProgress && isApproved) const SizedBox(width: 12),
        if (isApproved)
          Expanded(
            child: _buildActionButton(
              icon: Icons.upload_file,
              label: 'send documents'.tr,
              onPressed: () {
                Get.to(
                      () => OwnershipDocumentsView(projectId: widget.projectId),
                  transition: Transition.fade,
                  duration: const Duration(milliseconds: 1000),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildActionButton(
      {required IconData icon, required String label, required VoidCallback onPressed}) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label, style: const TextStyle(fontSize: 16)),
      style: ElevatedButton.styleFrom(
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 6,
        shadowColor: Colors.black.withOpacity(0.3),
      ),
    );
  }
}
