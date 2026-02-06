import 'package:get/get.dart';
import '../data/models/message.dart';
import '../services/openclaw_client.dart';
import '../controllers/settings_controller.dart';
import 'package:get_storage/get_storage.dart';

class ChatController extends GetxController {
  final messages = <Message>[].obs;
  final isLoading = false.obs;

  final _storage = GetStorage();
  late final SettingsController _settings;
  final OpenClawClient _client = OpenClawClient();

  @override
  void onInit() {
    super.onInit();
    _settings = Get.find<SettingsController>();
    _loadHistory();
  }

  void _loadHistory() {
    final raw = _storage.read<List>('chat_history') ?? [];
    messages.assignAll(raw.map((e) => Message.fromMap(e)).toList());
  }

  void _saveHistory() {
    _storage.write('chat_history', messages.map((e) => e.toMap()).toList());
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    messages.add(Message(text: trimmed, isUser: true, createdAt: DateTime.now()));
    final aiMsg = Message(text: '', isUser: false, createdAt: DateTime.now());
    messages.add(aiMsg);
    _saveHistory();

    isLoading.value = true;
    try {
      final stream = await _client.streamChat(
        prompt: trimmed,
        settings: _settings,
      );
      await for (final chunk in stream) {
        aiMsg.text += chunk;
        messages.refresh();
      }
    } catch (e) {
      aiMsg.text = 'Ошибка: $e';
      messages.refresh();
    } finally {
      isLoading.value = false;
      _saveHistory();
    }
  }

  void clearChat() {
    messages.clear();
    _saveHistory();
  }
}
