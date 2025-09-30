import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/settings_controller.dart';

class SettingsPage extends StatelessWidget {
  SettingsPage({super.key});
  final SettingsController controller = Get.find<SettingsController>();

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Colors.amber.shade600;

    return Scaffold(
      appBar: AppBar(

        title:  Text('settings'.tr),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        children: [

           Text(
            'display_options'.tr,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

              Obx(() => Card(
          child: SwitchListTile(
            title: Text(
              controller.isDarkMode.value ? 'dark'.tr : 'light'.tr,
            ),
            secondary: Icon(
              controller.isDarkMode.value ? Icons.dark_mode : Icons.light_mode,
              color: controller.isDarkMode.value ? Colors.blueGrey : Colors.yellow,
            ),
            value: controller.isDarkMode.value,
            onChanged: (val) => controller.toggleTheme(),
          ),
        )),

          const SizedBox(height: 30),

           Text(
            'language'.tr,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          Obx(() => Card(
                child: ListTile(
                  leading: const Icon(Icons.language),
                  title:  Text('select_language'.tr),
                  trailing: DropdownButton<String>(
                    value: controller.locale.value.languageCode,
                    items: const [
                      DropdownMenuItem(child: Text('العربية'), value: 'ar'),
                      DropdownMenuItem(child: Text('English'), value: 'en'),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        controller.changeLanguage(value);
                      }
                    },
                  ),
                ),
              )),

          const SizedBox(height: 30),

          const Divider(),

          const SizedBox(height: 20),

          ElevatedButton.icon(
            icon: const Icon(Icons.logout),
            label:  Text('logout'.tr),
            style: ElevatedButton.styleFrom(
              backgroundColor:  Colors.amber[600],
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: controller.logout,
          ),
        ],
      ),
    );
  }
}
