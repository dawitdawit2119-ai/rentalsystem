import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/fayda_fin_input_screen.dart';
import '../../features/auth/presentation/screens/fayda_otp_screen.dart';
import '../../features/contracts/data/contract_model.dart';
import '../../features/contracts/presentation/screens/contract_detail_screen.dart';
import '../../features/contracts/presentation/screens/contract_list_screen.dart';
import '../../features/contracts/presentation/screens/pdf_audit_viewer_screen.dart';
import '../../features/escrow/presentation/screens/handover_confirmation_screen.dart';
import '../../features/escrow/presentation/screens/payment_checkout_screen.dart';
import '../security/secure_storage.dart';

class AppRouter {
  final SecureStorage secureStorage;

  AppRouter({required this.secureStorage});

  late final GoRouter router = GoRouter(
    initialLocation: '/auth',
    routes: [
      // Authentication Routes
      GoRoute(
        path: '/auth',
        name: 'fayda-fin-input',
        builder: (context, state) => const FaydaFinInputScreen(),
      ),
      GoRoute(
        path: '/auth/otp',
        name: 'fayda-otp',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return FaydaOtpScreen(
            transactionId: extra['transactionId'] as String? ?? 'TX-FAYDA-DEFAULT',
            maskedPhone: extra['maskedPhone'] as String? ?? '+251 9** *** *88',
            expiresInSeconds: extra['expiresInSeconds'] as int? ?? 120,
            rawFin: extra['rawFin'] as String? ?? '',
            role: extra['role'] as String? ?? 'TENANT',
          );
        },
      ),

      // Contract Routes
      GoRoute(
        path: '/contracts',
        name: 'contracts-list',
        builder: (context, state) => const ContractListScreen(),
        routes: [
          GoRoute(
            path: ':id',
            name: 'contract-detail',
            builder: (context, state) {
              final contractId = state.pathParameters['id'] ?? '';
              final contract = state.extra as ContractModel?;
              return ContractDetailScreen(
                contractId: contractId,
                initialContract: contract,
              );
            },
            routes: [
              GoRoute(
                path: 'audit-pdf',
                name: 'contract-pdf-audit',
                builder: (context, state) {
                  final contract = state.extra as ContractModel;
                  return PdfAuditViewerScreen(contract: contract);
                },
              ),
            ],
          ),
        ],
      ),

      // Escrow Routes
      GoRoute(
        path: '/escrow/:contractId/checkout',
        name: 'escrow-checkout',
        builder: (context, state) {
          final contractId = state.pathParameters['contractId'] ?? '';
          final contract = state.extra as ContractModel;
          return PaymentCheckoutScreen(
            contractId: contractId,
            contract: contract,
          );
        },
      ),
      GoRoute(
        path: '/escrow/:contractId/handover',
        name: 'escrow-handover',
        builder: (context, state) {
          final contractId = state.pathParameters['contractId'] ?? '';
          final contract = state.extra as ContractModel;
          return HandoverConfirmationScreen(
            contractId: contractId,
            contract: contract,
          );
        },
      ),
    ],
  );
}
