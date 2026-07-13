import 'package:privado_id_wallet_app/core/services/platform_service.dart';

import 'service_factory_stub.dart'
    if (dart.library.js_interop) 'service_factory_web.dart'
    if (dart.library.io) 'service_factory_mobile.dart';

class ServiceFactory {
  static Future<PlatformService> getService() async {
    return getPlatformService();
  }
}
