import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';

class SettingsPage extends GetView<SettingsController> {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final hostCtrl = TextEditingController(text: controller.sshHost.value);
    final portCtrl = TextEditingController(text: controller.sshPort.value.toString());
    final userCtrl = TextEditingController(text: controller.sshUser.value);
    final localPortCtrl = TextEditingController(text: controller.sshLocalPort.value.toString());
    final agentCtrl = TextEditingController(text: controller.agentId.value);
    final tokenCtrl = TextEditingController(text: controller.gatewayToken.value);
    final passwordCtrl = TextEditingController(text: controller.sshPassword.value);
    final privateKeyCtrl = TextEditingController(text: controller.sshPrivateKey.value);

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки подключения')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('SSH', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(controller: hostCtrl, decoration: const InputDecoration(labelText: 'Host (IP/домен)')),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: TextField(controller: portCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Порт'))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: userCtrl, decoration: const InputDecoration(labelText: 'User'))),
              ],
            ),
            const SizedBox(height: 8),
            TextField(controller: localPortCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Локальный порт туннеля')),
            const SizedBox(height: 16),

            const Text('Аутентификация', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Obx(() => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(controller.usePasswordAuth.value ? 'Пароль (менее безопасно)' : 'SSH ключ (рекомендуется)'),
                  value: controller.usePasswordAuth.value,
                  onChanged: (v) => controller.usePasswordAuth.value = v,
                )),
            Obx(() => controller.usePasswordAuth.value
                ? TextField(
                    controller: passwordCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Пароль SSH'),
                  )
                : TextField(
                    controller: privateKeyCtrl,
                    maxLines: 6,
                    decoration: const InputDecoration(labelText: 'Приватный ключ (PEM)'),
                  )),

            const SizedBox(height: 16),
            const Text('Gateway', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(controller: tokenCtrl, decoration: const InputDecoration(labelText: 'OPENCLAW_GATEWAY_TOKEN')),
            const SizedBox(height: 8),
            TextField(controller: agentCtrl, decoration: const InputDecoration(labelText: 'Agent ID (например main)')),

            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () async {
                await controller.saveConnection(
                  host: hostCtrl.text.trim(),
                  port: int.tryParse(portCtrl.text) ?? 22,
                  user: userCtrl.text.trim(),
                  localPort: int.tryParse(localPortCtrl.text) ?? 18789,
                  agent: agentCtrl.text.trim().isEmpty ? 'main' : agentCtrl.text.trim(),
                  token: tokenCtrl.text.trim(),
                  usePassword: controller.usePasswordAuth.value,
                  password: passwordCtrl.text,
                  privateKey: privateKeyCtrl.text,
                );
                Get.snackbar('Сохранено', 'Настройки обновлены');
              },
              icon: const Icon(Icons.save),
              label: const Text('Сохранить'),
            ),
            const SizedBox(height: 24),

            const Text('Тема', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Obx(() => Row(
                  children: [
                    ChoiceChip(label: const Text('Светлая'), selected: controller.themeMode.value == 'light', onSelected: (_) => controller.setThemeMode('light')),
                    const SizedBox(width: 8),
                    ChoiceChip(label: const Text('Тёмная'), selected: controller.themeMode.value == 'dark', onSelected: (_) => controller.setThemeMode('dark')),
                    const SizedBox(width: 8),
                    ChoiceChip(label: const Text('Системная'), selected: controller.themeMode.value == 'system', onSelected: (_) => controller.setThemeMode('system')),
                  ],
                )),
          ],
        ),
      ),
    );
  }
}
