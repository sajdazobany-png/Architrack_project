

import 'package:architrack/onboard/first_screen.dart';
import 'package:architrack/onboard/second_screen.dart';
import 'package:architrack/onboard/thrid_screen.dart';
import 'package:architrack/view/auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/onboarding_controller.dart';

class OnboardScreen extends StatelessWidget {
  final controller = Get.put(OnboardingController());

  OnboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                onPageChanged: controller.updateIndex,
                controller: controller.pageController,
                children: const [
                  FirstScreen(),
                  SecondScreen(),
                  ThridScreen(),
                ],
              ),
            ),
            Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomIndicator(active: controller.pageIndex.value == 0),
                    const SizedBox(width: 5),
                    CustomIndicator(active: controller.pageIndex.value == 1),
                    const SizedBox(width: 5),
                    CustomIndicator(active: controller.pageIndex.value == 2),
                  ],
                )),
            Padding(
              padding: const EdgeInsets.all(30),
              child: Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () {
                          Get.to(AuthView());
                        },
                        child: Text(
                          controller.pageIndex.value == 2 ? "Sign In" : "Skip",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(255, 233, 183, 56),
                          ),
                        ),
                      ),
                      InkWell(
                         onTap: () {
    if (controller.pageIndex.value == 2) {
      
      Get.to(() => AuthView());
    } else {
      
      controller.nextPage();
    }},
                        child: Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 255, 199, 59),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            controller.pageIndex.value == 2 ? "Sign Up" : "Next",
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      )
                    ],
                  )),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomIndicator extends StatelessWidget {
  final bool active;
  const CustomIndicator({super.key, required this.active});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        color: active
            ? const Color.fromARGB(255, 255, 199, 59)
            : Colors.grey,
      ),
      width: active ? 30 : 10,
      height: 10,
    );
  }
}
