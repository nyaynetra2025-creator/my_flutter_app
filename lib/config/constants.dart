class AppConstants {
  // API Constants
  static const String geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';
  static const String openRouterBaseUrl =
      'https://openrouter.ai/api/v1/chat/completions';
  static const String openRouterModel =
      'deepseek/deepseek-r1-0528-qwen3-8b:free';

  // Legal Portal URLs
  static const String indiaCodePortal = 'https://www.indiacode.nic.in/';
  static const String lawMinistryPortal = 'https://lawmin.gov.in/';
  static const String googleSearchBase = 'https://www.google.com/search?q=';

  // File Constants
  static const int maxFileSizeBytes = 4 * 1024 * 1024; // 4MB
  static const List<String> allowedFileExtensions = [
    'pdf',
    'doc',
    'docx',
    'txt'
  ];

  // Chat Constants
  static const String legalExpertName = 'Dharma - Legal Expert';
  static const String defaultHintText =
      'Ask a legal question about Indian law...';
  static const String errorMessage =
      'Sorry, I encountered an error. Please try again later.';

  // App Constants
  static const String appName = 'NyayNetra';
  static const String appUrl = 'https://nyaynetra.com';

  // Colors
  static const int primaryColorValue = 0xFF37474F; // blueGrey[800]
  static const int secondaryColorValue = 0xFF1976D2; // blue[700]
  static const int errorColorValue = 0xFFD32F2F; // red[700]
  static const int successColorValue = 0xFF388E3C; // green[700]
}
