import 'package:architrack/controller/controller_profile.dart';
import 'package:architrack/controller/notification_controller.dart';
import 'package:architrack/view/Projects.dart';
import 'package:architrack/view/building_type.dart';
import 'package:architrack/view/chat_page.dart';
import 'package:architrack/view/notifications_page.dart';
import 'package:architrack/view/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controller/HomeController.dart';
import 'AfterSales.dart';
import 'Consultation.dart';
import 'FurnitureCompany.dart';
import 'ModelDetails.dart';
import 'Payments.dart';
import 'SettingsPage.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  final HomeController controller = Get.put(HomeController());
  final ProfileController profileController = Get.put(ProfileController());
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _iconsFadeAnimation;
  final themeAmber = Colors.amber[600]!;
  late Animation<Offset> readyModelsTitleSlide;
  late Animation<double> readyModelsTitleFade;
  late ScrollController _scrollController;
  double _currentModelsScrollOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500), // تم زيادة المدة
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );
    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.5, 0.8, curve: Curves.easeIn),
      ),
    );
    _iconsFadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.8, 1.0, curve: Curves.easeIn),
      ),
    );
    _animationController.forward();
    readyModelsTitleSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.4, 0.6, curve: Curves.easeOut),
      ),
    );
    readyModelsTitleFade = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.4, 0.6, curve: Curves.easeIn),
      ),
    );
    _scrollController = ScrollController();
    _scrollController.addListener(() {
      setState(() {
        _currentModelsScrollOffset = _scrollController.offset;
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Widget _getPage(int index) {
    switch (index) {
      case 0:
        return SingleChildScrollView(
          key: const ValueKey<int>(0),
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AnimatedAppBar(
                controller: controller,
                slideAnimation: _slideAnimation,
                fadeAnimation: _fadeAnimation,
                iconsFadeAnimation: _iconsFadeAnimation,
                themeColor: themeAmber,
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'ابحث ...',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Colors.grey.shade600, width: 2.0),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Colors.amber.shade600, width: 2.0),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Colors.grey.shade300, width: 2.0),
                    ),
                  ),
                ),
              ),

SizedBox(
    height: 220,
    child: Column(
    children: [
    Expanded(
    child: Obx(() {
    if (controller.displayedProjects.isEmpty) {
    return Center(child:CircularProgressIndicator(color: Colors.amber));
    }
    return PageView.builder(
    controller: controller.pageController,
    itemCount: controller.displayedProjects.length,
    onPageChanged: (index) => controller.currentPage.value = index,
    itemBuilder: (context, index) {
    final project = controller.displayedProjects[index];
    return AnimatedBuilder(
    animation: controller.pageController,
    builder: (context, child) {
    double value = 1.0;
    double rotation = 0.0;
    if (controller.pageController.position.haveDimensions) {
    final pageOffset = controller.pageController.page ?? controller.pageController.initialPage.toDouble();
    value = (1 - (pageOffset - index).abs() * 0.3).clamp(0.0, 1.0);
    rotation = (pageOffset - index) * 0.05;
    }
    return Transform.scale(
    scale: Curves.easeOut.transform(value),
    child: Transform.rotate(
    angle: rotation,
    child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Container(
    decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
    BoxShadow(
    color: Colors.black.withOpacity(0.2),
    blurRadius: 8,
    offset: const Offset(0, 4),
    ),
    ],
    ),
    child: ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: Stack(
    fit: StackFit.expand,
    children: [
    Image.network(
   project['image']!,
    fit: BoxFit.cover,
    ),
    Container(
    decoration: BoxDecoration(
    gradient: LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [
    Colors.black.withOpacity(0.6),
    Colors.transparent,
    ],
    ),
    ),
    ),
    Positioned(
    bottom: 16,
    left: 16,
    child: Obx(() {
    final isActive = index == controller.currentPage.value;
    return AnimatedOpacity(
    opacity: isActive ? 1.0 : 0.0,
    duration: const Duration(milliseconds: 400),
    curve: Curves.easeIn,
    child: Text(
    project['title']!,
    style: const TextStyle(
    color: Colors.white,
    fontSize: 22,
    fontWeight: FontWeight.bold,
    shadows: [
    Shadow(
    color: Colors.black54,
    offset: Offset(1, 1),
    blurRadius: 4,
    ),],
    ),),);}),),],),
    ),),),),);},);},
    );}),), ],),),
             
const SizedBox(height: 15),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Icon(
                        Icons.auto_stories,
                        size: 30,
                        color: Colors.amber.shade600,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'ready models'.tr,
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 10),
              SizedBox(
                height: 250,
                child: Obx(() {
                  if (controller.isLoadingModels.value) {
                    return const Center(
                        child: CircularProgressIndicator(color: Colors.amber));
                  } else if (controller.availableModels.isEmpty) {
                    return const Center(child: Text('لا توجد نماذج متاحة حالياً.'));
                  }
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    controller: _scrollController,
                    itemCount: controller.availableModels.length,
                    itemBuilder: (context, index) {
                      final model = controller.availableModels[index];
                      const cardWidth = 200.0 + 16.0;
                      final centerOffset =
                          _currentModelsScrollOffset + MediaQuery.of(context).size.width / 2;
                      final cardCenter = index * cardWidth + (cardWidth / 2);
                      final distance = (centerOffset - cardCenter).abs();
                      final scale = (1.0 -
                          (distance / (MediaQuery.of(context).size.width / 0.7)))
                          .clamp(0.9, 1.25);
                      return Transform.scale(
                        scale: scale,
                        child: Opacity(
                          opacity: scale,
                          child: GestureDetector(
                            onTap: () => Get.to(
                                  () => ModelDetailsView(),
                              arguments: {'id': model['id']},
                              transition: Transition.downToUp,
                              duration: const Duration(milliseconds: 900),
                              curve: Curves.easeOutCubic,
                            ),
                            child: Container(
                              width: 200,
                              margin: EdgeInsets.only(
                                right: index == controller.availableModels.length - 1
                                    ? 0
                                    : 5,
                              ),
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                elevation: 8,
                                shadowColor: Colors.amber.withOpacity(0.4),
                                clipBehavior: Clip.antiAlias,
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: Image.network(
                                        'https://brre1234-001-site1.qtempurl.com/' + model['primary_image'],
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Positioned(


bottom: 0,
                                      left: 0,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 12),
                                        decoration: BoxDecoration(
                                          color: Colors.amber.shade600,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.amber.withOpacity(0.5),
                                              blurRadius: 6,
                                              spreadRadius: 1,
                                              offset: const Offset(0, -3),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          model['name'],
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),

              const SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.explore,
                          size: 30,
                          color: Colors.amber.shade600,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'ابدأ رحلتك معنا',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              Get.to(
                                    () => ConsultationPage(),
                                transition: Transition.fadeIn,
                                duration: const Duration(milliseconds: 900),
                              );
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 5,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: ShaderMask(
                                      shaderCallback: (Rect bounds) {
                                        return LinearGradient(
                                          colors: [Colors.amber.shade700!, Colors.amber.shade400!],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ).createShader(bounds);
                                      },
                                      child: Icon(
                                        Icons.chat_bubble_outline,
                                        size: 60,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'طلب استشارة',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.amber.shade600,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              Get.to(
                                    () => BuildingTypeSelectionPage(),
                                transition: Transition.fadeIn,
                                duration: const Duration(milliseconds: 900),
                              );
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 5,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: ShaderMask(
                                      shaderCallback: (Rect bounds) {
                                        return LinearGradient(
                                          colors: [Colors.amber.shade700!, Colors.amber.shade400!],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ).createShader(bounds);
                                      },
                                      child: Icon(
                                        Icons.home_work_outlined,
                                        size: 60,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'تقديم طلب بناء',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.amber.shade600,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),


const SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Row(
                    children: [
                      SlideTransition(
                        position: Tween<Offset>(begin: const Offset(-0.2, 0), end: Offset.zero).animate(
                          CurvedAnimation(
                            parent: _animationController,
                            curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
                          ),
                        ),
                        child: FadeTransition(
                          opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                            CurvedAnimation(
                              parent: _animationController,
                              curve: const Interval(0.0, 0.8, curve: Curves.easeIn),
                            ),
                          ),
                          child: Icon(Icons.warning_amber_rounded, color: Colors.amber.shade600, size: 28),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SlideTransition(
                        position: Tween<Offset>(begin: const Offset(0.2, 0), end: Offset.zero).animate(
                          CurvedAnimation(
                            parent: _animationController,
                            curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
                          ),
                        ),
                        child: FadeTransition(
                          opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                            CurvedAnimation(
                              parent: _animationController,
                              curve: const Interval(0.0, 0.8, curve: Curves.easeIn),
                            ),
                          ),
                          child: Text(
                            'former customer warnings'.tr,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber.shade600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  children: [
                    Obx(() {
                      if (controller.isLoading.value) {
                        return const Center(
                            child: CircularProgressIndicator(color: Colors.amber));
                      }
                      if (controller.hasError.value) {
                        return Center(child: Text(controller.errorMessage.value, style: TextStyle(color: Colors.red)));
                      }
                      if (controller.customerWarnings.isEmpty) {
                        return  Center(child: Text('no warnings now'.tr));
                      }
                      return Column(
                        children: [
                          ...controller.customerWarnings.asMap().entries.map((entry) {
                            int index = entry.key;
                            Map<String, dynamic> warning = entry.value;
                            double delay = index * 0.1;


return SlideTransition(
                              position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
                                CurvedAnimation(
                                  parent: _animationController,
                                  curve: Interval(0.5 + delay, 1.0, curve: Curves.easeOut),
                                ),
                              ),
                              child: FadeTransition(
                                opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                                  CurvedAnimation(
                                    parent: _animationController,
                                    curve: Interval(0.5 + delay, 1.0, curve: Curves.easeIn),
                                  ),
                                ),
                                child: Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 5,
                                  margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        CircleAvatar(
                                          radius: 28,
                                          backgroundImage: warning['image'] != null
                                              ? (warning['image'] is String
                                              ? NetworkImage(warning['image'])                // لو كان رابط (قديمة)
                                              : FileImage(warning['image']) as ImageProvider) // لو صورة محلية من البروفايل
                                              : const NetworkImage('https://i.pravatar.cc/150'),
                                        ),

                                        const SizedBox(width: 16),


                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [

                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    warning['name'] ?? 'غير معروف',
                                                    style: const TextStyle(
                                                      fontSize: 17,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.black87,
                                                    ),
                                                  ),
                                                  Text(
                                                    warning['date'] != null && warning['date']!.toString().isNotEmpty
                                                        ? warning['date']!.toString().substring(0, 10)
                                                        : '',
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      color: Colors.grey.shade600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),


// نص التحذير
                                              Text(
                                                warning['warning'] ?? '',
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  color: Colors.grey.shade800,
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
                          }).toList(),

                          const SizedBox(height: 10),
                          FadeTransition(
                            opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                              CurvedAnimation(
                                parent: _animationController,
                                curve: const Interval(0.8, 1.0, curve: Curves.easeIn),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Center(
                                child: TextButton.icon(
                                  icon: Icon(Icons.add, color: Colors.amber.shade600),
                                  label: Text(
                                    'add a new warning'.tr,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.amber.shade600,
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  ),
                                  onPressed: () {
                                    _showAddWarningDialog(Get.context!);
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        );
      case 1:
        return ProjectsPage(key: const ValueKey<int>(1));
      case 2:
        return PaymentsScreen(key: const ValueKey<int>(2));
      case 3:
        return SettingsPage(key: const ValueKey<int>(3));
       case 4:
        return ChatScreen(
          key: const ValueKey<int>(4),

        );
      default:
        return const Center(
          key: ValueKey<int>(4),
          child: Text(
            'صفحة غير معروفة',
            style: TextStyle(fontSize: 24),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Obx(() {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (Widget child, Animation<double> animation) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.0, -1.0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            );
          },
          child: _getPage(controller.pageIndex.value),
        );
      }),
      bottomNavigationBar: Obx(() => CurvedNavigationBar(
        backgroundColor: Colors.transparent,
        color: themeAmber,
        buttonBackgroundColor: themeAmber,
        height: 55,
        animationDuration: const Duration(milliseconds: 300),
        index: controller.pageIndex.value,
        onTap: (index) => controller.pageIndex.value = index,
        items: const [
          Icon(Icons.home_outlined, size: 30, color: Colors.white),
          Icon(Icons.menu_book_outlined, size: 30, color: Colors.white),
          Icon(Icons.attach_money, size: 30, color: Colors.white),
          Icon(Icons.settings_outlined, size: 30, color: Colors.white),
          Icon(Icons.chat , size: 30,color: Colors.white,)
        ],
      )),
    );
  }
}

class _AnimatedAppBar extends StatelessWidget {
  final HomeController controller;
  final Animation<Offset> slideAnimation;
  final Animation<double> fadeAnimation;
  final Animation<double> iconsFadeAnimation;
  final Color themeColor;
  final ProfileController profileController = Get.find<ProfileController>();

  _AnimatedAppBar({
    super.key,
    required this.controller,
    required this.slideAnimation,
    required this.fadeAnimation,
    required this.iconsFadeAnimation,
    required this.themeColor,
  });

  @override
  Widget build(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(50), // أقل ارتفاع ممكن
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
    colors: [
              Color(0xFFFFB300),
              Color(0xFFFFC107),
              Color(0xFFFFD54F),
            ],

    begin: Alignment.topCenter,   
    end: Alignment.bottomCenter,  

  ),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withOpacity(0.15),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ],
),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: SafeArea(
          bottom: false,
          child: SlideTransition(
            position: slideAnimation,
            child: FadeTransition(
              opacity: fadeAnimation,
              child: Row(
                children: [
                  // صورة المستخدم صغيرة وناعمة
                  GestureDetector(
                    onTap: () => Get.to(
                      () => ProfilePage(),
                      transition: Transition.fadeIn,
                      duration: const Duration(milliseconds: 300),
                    ),
                    child: Hero(
                      tag: 'profile-pic',
                      child: Obx(() {
                        return CircleAvatar(
                          radius: 20,
                          backgroundImage: profileController.profileImage.value != null
                              ? FileImage(profileController.profileImage.value!) as ImageProvider
                              : const NetworkImage('https://i.pravatar.cc/150?img=3'),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // اسم المستخدم مختصر ونظيف
                  Expanded(
                    child: Obx(() => Text(
                          profileController.name.value.isNotEmpty
                              ? profileController.name.value
                              : 'Lubaba aldbeis',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                        )),
                  ),

                  // أيقونات الإجراءات Fade Smooth
                  FadeTransition(
                    opacity: iconsFadeAnimation,
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.phone, color: Colors.white, size: 30),
                          onPressed: () async {
                            final Uri phoneUri = Uri(scheme: 'tel', path: '0962058472');
                            if (await canLaunchUrl(phoneUri)) await launchUrl(phoneUri);
                          },
                        ),
                        Stack(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.notifications, color: Colors.white, size: 30),
                              onPressed: () => Get.to(
                                () => NotificationsPage(),
                                transition: Transition.rightToLeft,
                                duration: const Duration(milliseconds: 300),
                              ),
                            ),
                            Positioned(
                              right: 4,
                              top: 4,
                              child: Obx(() {
                                final notificationController = Get.find<NotificationController>();
                                final unreadCount = notificationController.notifications
                                    .where((n) => !n.isRead)
                                    .length;
                                if (unreadCount == 0) return const SizedBox();
                                return Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    "$unreadCount",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                );
                              }),
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}





void _showAddWarningDialog(BuildContext context) {
  final controller = Get.find<HomeController>();
  final profileController = Get.find<ProfileController>();
  final warningController = TextEditingController();

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return ScaleTransition(
        scale: CurvedAnimation(
          parent: ModalRoute.of(context)!.animation!,
          curve: Curves.slowMiddle,
        ),
        child: AlertDialog(
          title: Text('add a warning'.tr),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: warningController,
                  decoration: InputDecoration(labelText: 'warning'.tr),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.amber.shade600,
              ),
              child: Text('cancellation'.tr),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber.shade600,
                foregroundColor: Colors.white,
              ),
              child: Text('add'.tr),
              onPressed: () {
                final warning = warningController.text.trim();
                if (warning.isNotEmpty) {
                  // إضافة التحذير مع صورة واسم البروفايل مباشرة
                  controller.customerWarnings.add({
                    'name': profileController.name.value.isNotEmpty
                        ? profileController.name.value
                        : 'مستخدم',
                    'image': profileController.profileImage.value, // ملف الصورة
                    'date': DateTime.now().toString(),
                    'warning': warning,
                  });

                  Navigator.of(context).pop();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('please write the warning'.tr)),
                  );
                }
              },
            ),
          ],
        ),
      );
    },
  );
}
