import 'package:architrack/view/MaintenancePage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controller/ProjectsController.dart';
import '../controller/Stripe_Controller.dart';
import '../view/Details_show.dart';
import '../view/stripe.dart';
import '../widget/buttom.dart';

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  _ProjectsPageState createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> with TickerProviderStateMixin {
  final ProjectsController controller = Get.put(ProjectsController());
  final StripeController stripeController = Get.put(StripeController());

  List<AnimationController> _controllers = [];
  List<Animation<Offset>> _slideAnimations = [];
  List<Animation<double>> _fadeAnimations = [];

  @override
  void initState() {
    super.initState();

    ever(controller.projects, (_) {
      _initAnimations();
    });

    if (controller.filteredProjects.isNotEmpty) {
      _initAnimations();
    }
  }

  void _initAnimations() {
    for (var c in _controllers) {
      try {
        c.dispose();
      } catch (_) {}
    }

    _controllers = [];
    _slideAnimations = [];
    _fadeAnimations = [];

    final projects = controller.filteredProjects;

    for (int i = 0; i < projects.length; i++) {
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

  @override
  void dispose() {
    for (var c in _controllers) {
      try {
        c.dispose();
      } catch (_) {}
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: RefreshIndicator(
        onRefresh: () async {
          await controller.fetchProjects();
          _initAnimations();
        },
        child: CustomScrollView(
          slivers: [
            _buildCustomSliverAppBar(),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Column(
                  children: [
                    TextField(
                      onChanged: controller.updateSearch,
                      decoration: InputDecoration(
                        hintText: 'find your project'.tr,
                        prefixIcon: const Icon(Icons.search, color: Colors.grey),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.amber.shade700, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildFilterChips(),
                  ],
                ),
              ),
            ),
            Obx(() {
              final filtered = controller.filteredProjects;
              if (filtered.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Text('there are no matching projects'.tr, style: const TextStyle(fontSize: 18)),
                  ),
                );
              }

              final itemCount = filtered.length < _controllers.length ? filtered.length : _controllers.length;

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    if (index >= _controllers.length) return const SizedBox();
                    return AnimatedBuilder(
                      animation: _controllers[index],
                      builder: (context, child) {
                        return SlideTransition(
                          position: _slideAnimations[index],
                          child: FadeTransition(
                            opacity: _fadeAnimations[index],
                            child: _buildProjectCard(filtered[index]),
                          ),
                        );
                      },
                    );
                  },
                  childCount: filtered.length,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomSliverAppBar() {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 60,
      collapsedHeight: kToolbarHeight,
      backgroundColor: Colors.amber[600],
      title: Text(
        'projects'.tr,
        style: const TextStyle(color: Colors.white),
      ),
      centerTitle: true,
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Obx(() {
        return Row(
          children: ['all'.tr, 'end'.tr, 'endless'.tr].map((label) => _buildFilterChip(label)).toList(),
        );
      }),
    );
  }

  Widget _buildFilterChip(String label) {
    final bool isSelected = controller.filter.value == label;
    return GestureDetector(
      onTap: () => controller.updateFilter(label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.amber.shade600 : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(30),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: Colors.amber.shade400.withOpacity(0.5),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildProjectCard(Project project) {
    final statusIconData = _getStatusIcon(project.status);
    final statusIconColor = _getStatusColor(project.status);

    return InkWell(
      onTap: () {
        Get.to(
              () => DetailsScreen(projectStatus: project.status, projectId: project.id),
          transition: Transition.fade,
          duration: const Duration(milliseconds: 500),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: _getCardGradient(project.status),
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.amber.shade400.withOpacity(0.5),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    project.name,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.brown),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(statusIconData, color: statusIconColor, size: 28),
              ],
            ),
            const Divider(height: 20, color: Colors.brown),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoColumn('status'.tr, project.statusLabel),
                _buildInfoColumn('specifications'.tr, project.specificationsCount?.toString() ?? '-'),
                _buildInfoColumn('total price'.tr, project.totalPrice != null ? '${project.totalPrice}s.y' : '-'),
              ],
            ),
            const Divider(height: 20, color: Colors.brown),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildDateText('application date'.tr, project.appliedAt),
                _buildDateText(project.endAt != null ? 'date completion'.tr : 'انتهاء متوقع', project.endAt),
              ],
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // زر الدفع
                  ButtonWidget(
                    text: 'pay now'.tr,
                    icon: const Icon(Icons.payment, color: Colors.white),
                    backgroundColor: Colors.amber[600],
                    onTap: () async {
                      try {
                        final url = await stripeController.createStripeUrl(project.id.toString());
                        if (url != null) {
                          Get.to(() => StripeWebviewPage(url: url));
                        } else {
                          Get.snackbar('خطأ', 'فشل في جلب رابط الدفع');
                        }
                      } catch (e) {
                        Get.snackbar('خطأ', 'حدث خطأ أثناء محاولة الدفع');
                      }
                    },
                  ),

                  const SizedBox(height: 8),

                  // زر الصيانة يظهر فقط إذا كان المشروع منتهي
                  if (project.status == 'done')
                    ButtonWidget(
                      text: 'maintenance'.tr,
                      icon: const Icon(Icons.build, color: Colors.white),
                      backgroundColor: Colors.green[500],
                      onTap: () {
                        Get.to(() => MaintenancePage(projectId: project.id));
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black54)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.brown)),
      ],
    );
  }

  Widget _buildDateText(String title, String? dateString) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.black54)),
        if (dateString != null)
          Text(DateFormat('dd MMM yyyy').format(DateTime.parse(dateString)),
              style: const TextStyle(color: Colors.brown, fontWeight: FontWeight.w500, fontSize: 14)),
      ],
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.hourglass_empty;
      case 'approved':
        return Icons.check_circle_outline;
      case 'in_progress':
        return Icons.autorenew;
      case 'done':
        return Icons.check_circle;
      default:
        return Icons.info_outline;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.amber.shade200;
      case 'approved':
        return Colors.green.shade400;
      case 'in_progress':
        return Colors.orange.shade600;
      case 'done':
        return Colors.green.shade600;
      default:
        return Colors.blueGrey;
    }
  }

  List<Color> _getCardGradient(String status) {
    switch (status) {
      case 'pending':
        return [Colors.amber.shade100, Colors.amber.shade200];
      case 'approved':
        return [Colors.amber.shade200, Colors.amber.shade300];
      case 'in_progress':
        return [Colors.amber.shade200, Colors.amber.shade400];
      case 'done':
        return [Colors.amber.shade200, Colors.amber.shade500];
      default:
        return [Colors.amber.shade100, Colors.amber.shade200];
    }
  }
}
