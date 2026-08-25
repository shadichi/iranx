// Project imports:
import '../models/server.dart';
import '../res/env/irx_env_helper.dart';
import '../res/env/irx_env_key.dart';

class ServerController {
  // All variable
  Server? _server;

  // All getter
  Server get server {
    if (_server == null) {
      throw Exception(
        'Init Server First, the _server is null inside the ServerController',
      );
    }
    return _server!;
  }

  // Fetch server from pref
  Future<void> getServer() async {
    _server ?? _loadServerFromEnv();
  }

  void _loadServerFromEnv() {
    _server = Server(baseUrl: IrxEnvHelper.get(IrxEnvKey.baseUrl) ?? '');
  }
}
