import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../model/subtype_model.dart';

class NotificationController extends GetxController {
  final ApiService apiService = Get.find<ApiService>();

  var notifications = <NotificationModel>[].obs;
  var isLoading = false.obs;

  Set<String> _readIds = {};

  @override
  void onInit() {
    super.onInit();
    _loadReadIds();
    fetchNotifications();
  }

  Future<void> _loadReadIds() async {
    final prefs = await SharedPreferences.getInstance();
    _readIds = prefs.getStringList('read_notifications')?.toSet() ?? {};
  }

  Future<void> _saveReadIds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('read_notifications', _readIds.toList());
  }

  void addNotification(NotificationModel notif) {
    final exists = notifications.any((n) => n.id == notif.id);
    if (!exists) {
      final isRead = _readIds.contains(notif.id.toString());
      final newNotif = NotificationModel(
        id: notif.id,
        title: notif.title,
        body: notif.body,
        isRead: isRead,
        createdAt: notif.createdAt,
      );

      notifications.insert(0, newNotif);
      notifications.refresh();
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      await apiService.post(
        "/notifications/mark-as-read/$id",
        {},
        authRequired: true,
      );

      final index = notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        notifications[index] = NotificationModel(
          id: notifications[index].id,
          title: notifications[index].title,
          body: notifications[index].body,
          isRead: true,
          createdAt: notifications[index].createdAt,
        );
        _readIds.add(id.toString());
        await _saveReadIds();
        notifications.refresh();
      }
    } catch (e) {
      print("❌ Error marking as read: $e");
    }
  }

  void markAllAsRead() async {
    // تحديث القائمة بإنشاء نسخ جديدة مع isRead = true
    notifications.value = notifications.map((notif) {
      return NotificationModel(
        id: notif.id,
        title: notif.title,
        body: notif.body,
        isRead: true,
        createdAt: notif.createdAt,
      );
    }).toList();

    // حفظ كل المعرفات كمقروءة محلياً
    _readIds = notifications.map((n) => n.id.toString()).toSet();
    await _saveReadIds();

    // إذا كان عندك API لتحديث حالة الإشعارات في السيرفر، استدعه هنا
    // await apiService.post('/notifications/mark-all-as-read');
    notifications.refresh();
  }

  Future<void> fetchNotifications() async {
    try {
      isLoading.value = true;
      final response = await apiService.get("/notifications", authRequired: true);

      if (response != null) {
        final data = response is Map<String, dynamic> ? response["data"] : response;
        if (data is List) {
          notifications.value = data.map((n) {
            final id = n['id'];
            return NotificationModel(
              id: id,
              title: n['title'],
              body: n['body'],
              isRead: _readIds.contains(id.toString()),
              createdAt: n['created_at'] ?? DateTime.now().toString(),
            );
          }).toList();
        } else {
          notifications.clear();
        }
      }
    } catch (e) {
      print("❌ Error fetching notifications: $e");
      notifications.clear();
    } finally {
      isLoading.value = false;
    }
  }
}
