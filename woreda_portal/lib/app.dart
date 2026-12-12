import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/portal_theme.dart';
import 'core/routes/portal_router.dart';
import 'core/network/portal_api_client.dart';
import 'features/auth/bloc/clerk_auth_bloc.dart';
import 'features/dashboard/bloc/dashboard_bloc.dart';
import 'features/registry/bloc/registry_bloc.dart';
import 'features/compliance/bloc/compliance_bloc.dart';

class WoredaPortalApp extends StatelessWidget {
  final PortalApiClient apiClient;

  const WoredaPortalApp({
    super.key,
    required this.apiClient,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<PortalApiClient>.value(value: apiClient),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ClerkAuthBloc>(
            create: (ctx) => ClerkAuthBloc(apiClient: apiClient),
          ),
          BlocProvider<DashboardBloc>(
            create: (ctx) => DashboardBloc(apiClient: apiClient),
          ),
          BlocProvider<RegistryBloc>(
            create: (ctx) => RegistryBloc(apiClient: apiClient),
          ),
          BlocProvider<ComplianceBloc>(
            create: (ctx) => ComplianceBloc(apiClient: apiClient),
          ),
        ],
        child: MaterialApp(
          title: 'FDRE Woreda Municipal Rental Registry Portal',
          debugShowCheckedModeBanner: false,
          theme: PortalTheme.lightTheme,
          initialRoute: PortalRoutes.login,
          onGenerateRoute: PortalRoutes.onGenerateRoute,
        ),
      ),
    );
  }
}
