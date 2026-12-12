class ApiEndpoints {
  ApiEndpoints._();

  /// Default API base URL. Points to standard local development NestJS server.
  /// On Android emulator, 10.0.2.2 accesses host machine localhost.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api',
  );

  // Authentication & Fayda eKYC
  static const String faydaInitiate = '/auth/fayda/initiate';
  static const String faydaVerifyOtp = '/auth/fayda/verify-otp';
  static const String me = '/auth/me';

  // Contracts
  static const String contracts = '/contracts';
  static String contractDetail(String id) => '/contracts/$id';
  static String contractSign(String id) => '/contracts/$id/sign';
  static String contractPdf(String id) => '/contracts/$id/pdf';

  // Escrow & Payments
  static const String escrowCheckout = '/escrow/checkout';
  static String escrowVerify(String txRef) => '/escrow/verify/$txRef';
  static String escrowHandoverConfirm(String contractId) =>
      '/escrow/handover-confirm/$contractId';
}
