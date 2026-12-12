import 'package:flutter/material.dart';
import 'app.dart';
import 'core/network/portal_api_client.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final apiClient = PortalApiClient();

  runApp(WoredaPortalApp(apiClient: apiClient));
}
