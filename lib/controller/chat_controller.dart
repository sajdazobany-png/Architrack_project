
import 'dart:convert';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:architrack/services/api_service.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:http/http.dart' as http;

class ChatController extends GetxController {
  final RxList<Map<String, dynamic>> messages = <Map<String, dynamic>>[].obs;
  final ApiService _apiService = ApiService();

  late PusherChannelsFlutter _pusher;
  late String _channelName;
  late String currentUserId;

  final String channelPrefix = "chat.client.";

  @override
  void onInit() {
    super.onInit();
    _loadUserId().then((_) {
      if (currentUserId.isNotEmpty) {
        _initPusher();
        getMessagesWithAdmin();
      } else {
        print("currentUserId is empty!");
      }
    });
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    currentUserId = prefs.getString("id") ?? "";
    print(" Loaded currentUserId: $currentUserId");
  }

  Future<void> _initPusher() async {
    try {
      _pusher = PusherChannelsFlutter.getInstance();

      await _pusher.init(
        apiKey: '731c05665548170e3795',
        cluster: 'mt1',
        onConnectionStateChange: (current, previous) {
          print("🔌 Connection: $previous → $current");
        },
        onError: (message, code, e) {
          print(" Error: $message | code: $code | exception: $e");
        },
      );

      await _pusher.connect();

      _channelName = "$channelPrefix$currentUserId";
      await _pusher.subscribe(
        channelName: _channelName,
        onEvent: (event) => _handleEvent(event, "[CLIENT]"),
      );
      print(" Listening on client channel: $_channelName");

      const adminChannel = "chat.user.1";
      await _pusher.subscribe(
        channelName: adminChannel,
        onEvent: (event) => _handleEvent(event, "[ADMIN]"),
      );
      print(" Listening on admin channel: $adminChannel");
    } catch (e) {
      print(" Error initializing Pusher: $e");
    }
  }

  void _handleEvent(PusherEvent event, String source) {
    print(" $source Event on ${event.channelName}");
    print(" Event: ${event.eventName}");
    print(" Data: ${event.data}");

    try {
      dynamic raw = event.data;
      Map<String, dynamic> data;

      if (raw is String) {
        data = jsonDecode(raw);
      } else if (raw is Map) {
        data = Map<String, dynamic>.from(raw);
      } else {
        print(" Unknown data type: ${raw.runtimeType}");
        return;
      }

      // 🔹 التعديل هنا: رسائل الأدمن تجي داخل data["message"]
      Map<String, dynamic> messageData = data["message"] ?? {};
      Map<String, dynamic> senderData = data["user"] ?? {};

      final isMe = messageData["sender_id"]?.toString() == currentUserId;

      messages.add({
        "id": messageData["id"] ?? DateTime.now().millisecondsSinceEpoch,
        "type": "text",
        "content": messageData["content"] ?? "",
        "sender": senderData,
        "isMe": isMe,
        "time": DateFormat.Hm().format(DateTime.now()),
      });
    } catch (e) {
      print(" Error parsing $source event: $e");
    }
  }

  Future<void> getMessagesWithAdmin() async {
    try {
      final response = await _apiService.get("/chat/get-messages-with-admin");
      if (response.containsKey("data")) {
        final serverMessages = response["data"] as List<dynamic>;
        for (var msg in serverMessages) {
          String formattedTime = DateFormat.Hm().format(DateTime.now());
          if (msg["create_at"] != null) {
            try {
              final parsedDate = DateTime.parse(msg["create_at"].toString());
              formattedTime = DateFormat.Hm().format(parsedDate);
            } catch (_) {}
          }

          bool isMe = msg["sender_id"].toString() == currentUserId;

    messages.addIf(
    !messages.any((m) => m["id"]?.toString() == msg["id"].toString()),
    {
    "id": msg["id"] ?? DateTime.now().millisecondsSinceEpoch,
    "type": "text",
    "content": msg["message"] ?? "",
    "sender": msg["user"] ?? "unknown",
    "isMe": isMe,
    "time": formattedTime,
    },
    );
    }
    }
    } catch (e) {
    print(" Error fetching messages: $e");
    }
  }

  Future<void> sendMessageToAdmin({String? content, String? filePath}) async {
    try {
      final uri = Uri.parse("${_apiService.baseUrl}/chat/send-message-to-admin");
      var request = http.MultipartRequest('POST', uri);

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      if (content != null && content.isNotEmpty) {
        request.fields['content'] = content;
      }

      if (filePath != null) {
        request.files.add(await http.MultipartFile.fromPath('attachment', filePath));
      }

      final response = await request.send();
      final respStr = await response.stream.bytesToString();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        messages.add({
          "id": DateTime.now().millisecondsSinceEpoch,
          "type": filePath != null ? "file" : "text",
          "content": content ?? "",
          "path": filePath,
          "name": filePath != null ? filePath.split('/').last : null,
          "isMe": true,
          "sender": {"id": currentUserId, "name": "Me"},
          "time": DateFormat.Hm().format(DateTime.now()),
        });
        print("✅ Message sent successfully");
      } else {
        print("❌ Failed to send: ${response.statusCode} - $respStr");
      }
    } catch (e) {
      print("❌ Error sending message: $e");
    }
  }

  @override
  void onClose() async {
    try {
      await _pusher.unsubscribe(channelName: _channelName);
      await _pusher.unsubscribe(channelName: "chat.user.1");
      await _pusher.disconnect();
    } catch (e) {
      print(" Error during cleanup: $e");
    }
    super.onClose();
  }
}