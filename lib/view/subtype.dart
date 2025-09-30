import 'package:architrack/controller/build_typecontroller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'external_details.dart';

class SubtypePage extends StatefulWidget {
  final int parentId;
  final String typeName;

  const SubtypePage({Key? key, required this.parentId, required this.typeName})
      : super(key: key);

  @override
  State<SubtypePage> createState() => _SubtypePageState();
}

class _SubtypePageState extends State<SubtypePage> with TickerProviderStateMixin {
  final BuildingTypeController controller = Get.find();

  late List<AnimationController> _controllers;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _scaleAnimations;
  late List<Animation<double>> _fadeAnimations;

  @override
  void initState() {
    super.initState();
    controller.fetchSubtypes(widget.parentId);
    controller.selectedTypeName.value = widget.typeName;

    _controllers = [];
    _slideAnimations = [];
    _scaleAnimations = [];
    _fadeAnimations = [];
  }

  void _initAnimations(int count) {
    for (var c in _controllers) {
      c.dispose();
    }

    _controllers = [];
    _slideAnimations = [];
    _scaleAnimations = [];
    _fadeAnimations = [];

    for (int i = 0; i < count; i++) {
      final animController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 800),
      );

      // Slide من اليمين واليسار بالتناوب
      final slideAnim = Tween<Offset>(
        begin: i % 2 == 0 ? const Offset(-0.5, 0.2) : const Offset(0.5, 0.2),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animController, curve: Curves.easeOut));

      // Scale من صغير إلى طبيعي مع Pop effect
      final scaleAnim = Tween<double>(begin: 0.8, end: 1.0)
          .animate(CurvedAnimation(parent: animController, curve: Curves.easeOutBack));

      // Fade in
      final fadeAnim = Tween<double>(begin: 0.0, end: 1.0)
          .animate(CurvedAnimation(parent: animController, curve: Curves.easeIn));

      _controllers.add(animController);
      _slideAnimations.add(slideAnim);
      _scaleAnimations.add(scaleAnim);
      _fadeAnimations.add(fadeAnim);

      // تأخير متدرج لكل كارد
      Future.delayed(Duration(milliseconds: 150 * i), () {
        if (mounted) animController.forward();
      });
    }
  }

  @override
  void dispose() {
    for (var c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Obx(() => Text(' types of construction ${controller.selectedTypeName.value}'.tr)),
        centerTitle: true,
        backgroundColor: Colors.amber[600],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: TextField(
              onChanged: controller.filterSubtypes,
              decoration: InputDecoration(
                hintText: 'search Types constraction'.tr,
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              final count = controller.filteredSubtypes.length;
              if (_controllers.length != count) {
                _initAnimations(count);
              }

              return GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: count,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.85,
                ),
                itemBuilder: (context, index) {
                  final subtype = controller.filteredSubtypes[index];

                  return AnimatedBuilder(
                    animation: _controllers[index],
                    builder: (context, child) {
                      return FadeTransition(
                        opacity: _fadeAnimations[index],
                        child: SlideTransition(
                          position: _slideAnimations[index],
                          child: ScaleTransition(
                            scale: _scaleAnimations[index],
                            child: _buildSubtypeCard(subtype),
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtypeCard(subtype) {
    return StatefulBuilder(
      builder: (context, setState) {
        bool isPressed = false;

        return GestureDetector(
          onTapDown: (_) => setState(() => isPressed = true),
          onTapUp: (_) {
            setState(() => isPressed = false);
            Get.to(() => ExternalSpecsPage(),
                arguments: {
                  'buildingTypeId': subtype.id,
                  'type': 'exterior',
                },
                transition: Transition.fade,
                duration: const Duration(milliseconds: 500));
          },
          onTapCancel: () => setState(() => isPressed = false),
          child: AnimatedScale(
            scale: isPressed ? 1.05 : 1.0, // Pop effect عند الضغط
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOutBack,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    colors: [
                      Colors.amber.shade700,
                      Colors.amber.shade400,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(18)),
                        child: (subtype.imagePath.isNotEmpty)
                            ? Image.network(
                          subtype.imagePath,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.asset(
                              'assets/sala.jpg',
                              width: double.infinity,
                              fit: BoxFit.cover,
                            );
                          },
                        )
                            : Image.asset(
                          'assets/mol.jpg',
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subtype.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            subtype.description,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
