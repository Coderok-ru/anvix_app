import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../controllers/chat_controller.dart';
import '../../theme/app_colors.dart';

class ChatPage extends GetView<ChatController> {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final inputController = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Anvix Chat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Get.toNamed('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Obx(() => ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: controller.messages.length,
                    itemBuilder: (_, index) {
                      final msg = controller.messages[index];
                      final isUser = msg.isUser;
                      final bubbleColor = isUser
                          ? (isDark ? AppColors.darkUserBubble : AppColors.lightUserBubble)
                          : (isDark ? AppColors.darkAiBubble : AppColors.lightAiBubble);
                      final textColor = isDark ? Colors.white : Colors.black87;
                      return Align(
                        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                          decoration: BoxDecoration(
                            color: bubbleColor,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: isUser
                              ? Text(msg.text, style: TextStyle(color: textColor, fontSize: 16))
                              : MarkdownBody(data: msg.text, styleSheet: MarkdownStyleSheet(p: TextStyle(color: textColor, fontSize: 16))),
                        ),
                      );
                    },
                  )),
            ),
            Obx(() => controller.isLoading.value
                ? const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: LinearProgressIndicator(minHeight: 2),
                  )
                : const SizedBox.shrink()),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: inputController,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Введите сообщение…',
                        border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
                      ),
                      onSubmitted: (_) => _send(controller, inputController),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () => _send(controller, inputController),
                  )
                ],
              ),
            )
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => controller.clearChat(),
        label: const Text('Очистить'),
        icon: const Icon(Icons.delete_outline),
      ),
    );
  }

  void _send(ChatController controller, TextEditingController inputController) {
    final text = inputController.text.trim();
    if (text.isEmpty) return;
    controller.sendMessage(text);
    inputController.clear();
  }
}
