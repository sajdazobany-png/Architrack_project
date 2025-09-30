
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:architrack/controller/chat_controller.dart';

class ChatScreen extends StatelessWidget {
  final TextEditingController _controller = TextEditingController();

  ChatScreen({super.key});

  Widget _buildMessage(Map<String, dynamic> message) {
    final isMe = message["isMe"] ?? false;
    Color startColor = isMe ? Colors.yellow.shade300 : Colors.grey.shade300;
    Color endColor = isMe ? Colors.orange.shade200 : Colors.grey.shade100;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [startColor, endColor]),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: isMe ? const Radius.circular(15) : const Radius.circular(0),
            bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(15),
          ),
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMe)
              Text(
                message["sender"] is Map
                    ? message["sender"]["name"] ?? "unknown"
                    : message["sender"] ?? "unknown",
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            Text(
              message["content"] ?? "",
              style: const TextStyle(color: Colors.black),
            ),
            const SizedBox(height: 5),
            Text(
              message["time"] ?? "",
              style: const TextStyle(fontSize: 10, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickMedia(ChatController controller) async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (result != null) {
      final file = result.files.single;
      await controller.sendMessageToAdmin(filePath: file.path, content: "");
    }
  }

  @override
  Widget build(BuildContext context) {
    final ChatController controller = Get.put(ChatController());


    return Scaffold(
    appBar: AppBar(
    title: Text('chat'.tr),
    backgroundColor: Colors.amber[600],
    elevation: 2,
    leading: const Icon(Icons.chat),
    ),
    body: Column(
    children: [
    Expanded(
    child: Obx(
    () => ListView.builder(
    itemCount: controller.messages.length,
    itemBuilder: (context, index) {
    return _buildMessage(controller.messages[index]);
    },
    ),
    ),
    ),
    Container(
    color: Colors.grey.shade200,
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    child: Row(
    children: [
    IconButton(
    icon: const Icon(Icons.attach_file),
    onPressed: () => _pickMedia(controller),
    color: Colors.amber[600],
    ),
    Expanded(
    child: TextField(
    controller: _controller,
    decoration: InputDecoration(
    hintText: 'enter your message here'.tr,
    border: InputBorder.none,
    ),
    ),
    ),
    IconButton(
    icon: const Icon(Icons.send),
    onPressed: () async {
    if (_controller.text.isNotEmpty) {
    await controller.sendMessageToAdmin(content: _controller.text);
    _controller.clear();
    }
    },
    color: Colors.amber[600],
    ),
    ],
    ),
    ),
    ],
    ),
    );
  }
}