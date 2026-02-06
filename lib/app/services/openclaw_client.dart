import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import '../controllers/settings_controller.dart';
import 'ssh_tunnel_service.dart';

class OpenClawClient {
  final Dio _dio = Dio();
  final SshTunnelService _tunnel = SshTunnelService();

  Future<Stream<String>> streamChat({
    required String prompt,
    required SettingsController settings,
  }) async {
    if (settings.sshHost.value.isEmpty || settings.gatewayToken.value.isEmpty) {
      throw Exception('Заполните SSH и Gateway токен в настройках');
    }

    final localPort = settings.sshLocalPort.value;
    await _tunnel.openTunnel(
      host: settings.sshHost.value,
      port: settings.sshPort.value,
      user: settings.sshUser.value,
      localPort: localPort,
      remoteHost: '127.0.0.1',
      remotePort: 18789,
      password: settings.usePasswordAuth.value ? settings.sshPassword.value : null,
      privateKey: settings.usePasswordAuth.value ? null : settings.sshPrivateKey.value,
    );

    final url = 'http://127.0.0.1:$localPort/v1/chat/completions';
    final body = {
      'model': 'openclaw',
      'stream': true,
      'messages': [
        {'role': 'user', 'content': prompt}
      ]
    };

    final response = await _dio.post<ResponseBody>(
      url,
      data: jsonEncode(body),
      options: Options(
        responseType: ResponseType.stream,
        headers: {
          'Authorization': 'Bearer ${settings.gatewayToken.value}',
          'Content-Type': 'application/json',
          'x-openclaw-agent-id': settings.agentId.value,
        },
      ),
    );

    final controller = StreamController<String>();
    response.data!.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
      if (!line.startsWith('data:')) return;
      final data = line.substring(5).trim();
      if (data == '[DONE]') {
        controller.close();
        return;
      }
      try {
        final jsonData = jsonDecode(data) as Map<String, dynamic>;
        final choices = jsonData['choices'] as List<dynamic>;
        if (choices.isNotEmpty) {
          final delta = choices.first['delta'];
          final content = delta != null ? delta['content'] : null;
          if (content != null && content.toString().isNotEmpty) {
            controller.add(content.toString());
          }
        }
      } catch (_) {
        // ignore malformed SSE lines
      }
    }, onError: controller.addError, onDone: () => controller.close());

    return controller.stream;
  }
}
