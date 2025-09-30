import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/notification_controller.dart';
import '../model/subtype_model.dart';

class NotificationsPage extends StatelessWidget {
  final NotificationController controller = Get.put(NotificationController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text('notifications'.tr),
        backgroundColor: Colors.amber[600],
        actions: [
          Obx(() {
            final hasUnread = controller.notifications.any((n) => !n.isRead);
            return hasUnread
                ? IconButton(
                    icon: const Icon(Icons.done_all),
                    tooltip: 'determine all as a read'.tr,
                    onPressed: () {
                      controller.markAllAsRead();
                    },
                  )
                : const SizedBox.shrink();
          }),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.notifications.isEmpty) {
          return  Center(child: Text('there ara no notification'.tr));
        }

        return RefreshIndicator(
          onRefresh: controller.fetchNotifications,
          child: ListView.builder(
            itemCount: controller.notifications.length,
            itemBuilder: (context, index) {
              final notif = controller.notifications[index];
              return ListTile(
                title: Text(
                  notif.title,
                  style: TextStyle(
                    fontWeight: notif.isRead ? FontWeight.normal : FontWeight.bold,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(notif.body),
                    const SizedBox(height: 4),
                    Text(
                      notif.createdAt ?? "",
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                trailing: notif.isRead
                    ? null
                    : Icon(Icons.circle, color: Colors.amber[600], size: 12),
                tileColor: notif.isRead ? Colors.white : Colors.amber[50],
                onTap: () {
                  controller.markAsRead(notif.id);
                },
              );
            },
          ),
        );
      }),
    );
  }
}
