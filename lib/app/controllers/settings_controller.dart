import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SettingsController extends GetxController {
  final _box = GetStorage();
  final _secure = const FlutterSecureStorage();

  // Non-secret
  final themeMode = 'system'.obs;
  final sshHost = ''.obs;
  final sshPort = 22.obs;
  final sshUser = 'root'.obs;
  final sshLocalPort = 18789.obs;
  final agentId = 'main'.obs;

  // Secret (secure storage)
  final gatewayToken = ''.obs;
  final sshPassword = ''.obs;
  final sshPrivateKey = ''.obs;

  final usePasswordAuth = true.obs;

  @override
  void onInit() {
    super.onInit();
    themeMode.value = _box.read('themeMode') ?? 'system';
    sshHost.value = _box.read('sshHost') ?? '';
    sshPort.value = _box.read('sshPort') ?? 22;
    sshUser.value = _box.read('sshUser') ?? 'root';
    sshLocalPort.value = _box.read('sshLocalPort') ?? 18789;
    agentId.value = _box.read('agentId') ?? 'main';
    usePasswordAuth.value = _box.read('usePasswordAuth') ?? true;
    _loadSecrets();
  }

  Future<void> _loadSecrets() async {
    gatewayToken.value = await _secure.read(key: 'gatewayToken') ?? '';
    sshPassword.value = await _secure.read(key: 'sshPassword') ?? '';
    sshPrivateKey.value = await _secure.read(key: 'sshPrivateKey') ?? '';
  }

  void setThemeMode(String mode) {
    themeMode.value = mode;
    _box.write('themeMode', mode);
  }

  Future<void> saveConnection({
    required String host,
    required int port,
    required String user,
    required int localPort,
    required String agent,
    required String token,
    required bool usePassword,
    String password = '',
    String privateKey = '',
  }) async {
    sshHost.value = host;
    sshPort.value = port;
    sshUser.value = user;
    sshLocalPort.value = localPort;
    agentId.value = agent;
    usePasswordAuth.value = usePassword;

    _box.write('sshHost', host);
    _box.write('sshPort', port);
    _box.write('sshUser', user);
    _box.write('sshLocalPort', localPort);
    _box.write('agentId', agent);
    _box.write('usePasswordAuth', usePassword);

    gatewayToken.value = token;
    await _secure.write(key: 'gatewayToken', value: token);

    if (usePassword) {
      sshPassword.value = password;
      await _secure.write(key: 'sshPassword', value: password);
    } else {
      sshPrivateKey.value = privateKey;
      await _secure.write(key: 'sshPrivateKey', value: privateKey);
    }
  }
}
