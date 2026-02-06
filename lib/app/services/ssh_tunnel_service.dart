import 'dart:io';
import 'package:dartssh2/dartssh2.dart';

class SshTunnelService {
  SSHClient? _client;
  SSHForwardedPort? _forwarded;

  Future<int> openTunnel({
    required String host,
    required int port,
    required String user,
    required int localPort,
    required String remoteHost,
    required int remotePort,
    String? password,
    String? privateKey,
  }) async {
    if (_client != null) return localPort;

    final socket = await SSHSocket.connect(host, port);

    List<SSHKeyPair> keys = [];
    if (privateKey != null && privateKey.trim().isNotEmpty) {
      keys = SSHKeyPair.fromPem(privateKey);
    }

    _client = SSHClient(
      socket,
      username: user,
      onPasswordRequest: () => password ?? '',
      identities: keys.isNotEmpty ? keys : null,
    );

    _forwarded = await _client!.forwardLocal('127.0.0.1', localPort, remoteHost, remotePort);
    return localPort;
  }

  Future<void> closeTunnel() async {
    await _forwarded?.close();
    await _client?.close();
    _forwarded = null;
    _client = null;
  }
}
