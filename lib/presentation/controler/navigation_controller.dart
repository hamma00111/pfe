import 'package:get/get.dart';

class NavigationController extends GetxController {
  static NavigationController get instance => Get.find();

  final Rx<int> selectedIndex = 0.obs;

  void changePage(int index) {
    selectedIndex.value = index;
  }
}
