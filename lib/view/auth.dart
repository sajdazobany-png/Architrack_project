import 'package:architrack/controller/auth_controller.dart';
import 'package:architrack/services/api_service.dart';
import 'package:architrack/view/sign_in.dart';
import 'package:architrack/view/sign_up.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthView extends StatefulWidget {
  const AuthView({super.key});

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> with SingleTickerProviderStateMixin {
  late TabController tabController;
  final RxInt selectedTabIndex = 0.obs;
  final authController = Get.put(AuthController(ApiService()));

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);

    tabController.addListener(() {
      selectedTabIndex.value = tabController.index;
    });
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/logo.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 200),
            Obx(() => TabBar(
                  controller: tabController,
                  indicator: BoxDecoration(
                    color: Colors.white,
                    borderRadius: selectedTabIndex.value == 0
                        ? const BorderRadius.only(topRight: Radius.circular(20))
                        : const BorderRadius.only(topLeft: Radius.circular(20)),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.amberAccent,
                  unselectedLabelColor: Colors.grey,
                  tabs:  [
                    Tab(text: 'SIGN UP'.tr),
                    Tab(text: 'SIGN IN'.tr),
                  ],
                )),
            Expanded(
              child: TabBarView(
                controller: tabController,
                children: const [
                  SignUpPage(),
                  SignInPage(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
