import 'package:privado_id_wallet_app/core/services/platform_service.dart';
import 'package:privado_id_wallet_app/core/services/mock_polygon_id_service.dart';

Future<PlatformService> getPlatformService() async {
  return MockPolygonIdService.getInstance();
}
