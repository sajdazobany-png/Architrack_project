import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingController extends GetxController {
  var pageIndex = 0.obs;
  PageController pageController = PageController();

  void nextPage() {
    if (pageIndex < 2) {
      pageController.animateToPage(
        pageIndex.value + 1,
        duration: Duration(milliseconds: 250),
        curve: Curves.linear,
      );
    }
  }

  void updateIndex(int value) {
    pageIndex.value = value;
  }
}
