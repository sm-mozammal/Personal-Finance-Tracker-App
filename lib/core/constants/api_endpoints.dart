class ApiEndpoints {
  static const String appName = 'SpendArc';
  static const String baseUrl = 'https://api.spendarc.example';
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const String transactionsBox = 'transactions_box';
  static const String syncQueueBox = 'sync_queue_box';
}
