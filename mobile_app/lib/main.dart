import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app.dart';
import 'core/network/api_client.dart';
import 'core/routes/app_router.dart';
import 'core/security/secure_storage.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_event.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/contracts/bloc/contract_bloc.dart';
import 'features/contracts/data/contract_repository.dart';
import 'features/escrow/bloc/escrow_bloc.dart';
import 'features/escrow/data/escrow_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay styling
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Core Service Initialization
  final secureStorage = SecureStorage();
  final apiClient = ApiClient(secureStorage: secureStorage);

  // Repositories
  final authRepository = AuthRepository(
    apiClient: apiClient,
    secureStorage: secureStorage,
  );
  final contractRepository = ContractRepository(
    apiClient: apiClient,
  );
  final escrowRepository = EscrowRepository(
    apiClient: apiClient,
    contractRepository: contractRepository,
  );

  // BLoCs
  final authBloc = AuthBloc(authRepository: authRepository)
    ..add(const AuthCheckRequested());
  final contractBloc = ContractBloc(contractRepository: contractRepository);
  final escrowBloc = EscrowBloc(escrowRepository: escrowRepository);

  // Router
  final appRouter = AppRouter(secureStorage: secureStorage);

  runApp(
    RentalApp(
      router: appRouter.router,
      authBloc: authBloc,
      contractBloc: contractBloc,
      escrowBloc: escrowBloc,
    ),
  );
}
