import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/contracts/bloc/contract_bloc.dart';
import 'features/escrow/bloc/escrow_bloc.dart';

class RentalApp extends StatelessWidget {
  final GoRouter router;
  final AuthBloc authBloc;
  final ContractBloc contractBloc;
  final EscrowBloc escrowBloc;

  const RentalApp({
    super.key,
    required this.router,
    required this.authBloc,
    required this.contractBloc,
    required this.escrowBloc,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<ContractBloc>.value(value: contractBloc),
        BlocProvider<EscrowBloc>.value(value: escrowBloc),
      ],
      child: MaterialApp.router(
        title: 'Ethiopian Digital Rental & Escrow Platform',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: router,
      ),
    );
  }
}
