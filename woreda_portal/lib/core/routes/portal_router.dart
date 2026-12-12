import 'package:flutter/material.dart';
import '../../features/auth/presentation/screens/clerk_login_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_overview_screen.dart';
import '../../features/registry/presentation/screens/contract_registry_screen.dart';
import '../../features/registry/presentation/screens/contract_review_screen.dart';
import '../../features/compliance/presentation/screens/proclamation_compliance_screen.dart';

class PortalRoutes {
  PortalRoutes._();

  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String registry = '/registry';
  static const String contractReview = '/registry/review';
  static const String compliance = '/compliance';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final uri = Uri.parse(settings.name ?? '/');

    if (uri.path == login) {
      return MaterialPageRoute(
        builder: (_) => const ClerkLoginScreen(),
        settings: settings,
      );
    }

    if (uri.path == dashboard || uri.path == '/') {
      return MaterialPageRoute(
        builder: (_) => const DashboardOverviewScreen(),
        settings: settings,
      );
    }

    if (uri.path == registry) {
      return MaterialPageRoute(
        builder: (_) => const ContractRegistryScreen(),
        settings: settings,
      );
    }

    if (uri.path.startsWith(contractReview)) {
      // Check if id is in path: /registry/review/:id or in arguments
      String? contractId;
      if (uri.pathSegments.length >= 3) {
        contractId = uri.pathSegments[2];
      } else if (settings.arguments is String) {
        contractId = settings.arguments as String;
      }

      return MaterialPageRoute(
        builder: (_) => ContractReviewScreen(contractId: contractId ?? 'cnt-101'),
        settings: settings,
      );
    }

    if (uri.path == compliance) {
      return MaterialPageRoute(
        builder: (_) => const ProclamationComplianceScreen(),
        settings: settings,
      );
    }

    // Default fallback to dashboard
    return MaterialPageRoute(
      builder: (_) => const DashboardOverviewScreen(),
      settings: settings,
    );
  }
}
