/// Runtime configuration. Nothing here is hard-wired to a backend: base URL and
/// every endpoint path are injected at build time until the FastAPI contract
/// is final, e.g.
///
///   flutter run \
///     --dart-define=MINDUP_USE_MOCK=false \
///     --dart-define=MINDUP_BASE_URL=http://10.0.2.2:8000 \
///     --dart-define=MINDUP_EP_PREDICT=/your/predict/path \
///     --dart-define=MINDUP_EP_CHAT=/your/chat/path
class AppConfig {
  AppConfig._();

  /// When true no network calls are made and every AI-style output is clearly
  /// labelled MOCK in the UI. Use `--dart-define=MINDUP_USE_MOCK=false` for real mode.
  static const bool useMockBackend =
      bool.fromEnvironment('MINDUP_USE_MOCK', defaultValue: false);

  static const String baseUrl =
      String.fromEnvironment('MINDUP_BASE_URL',
          defaultValue: 'http://10.0.2.2:8000');

  static const Duration requestTimeout = Duration(seconds: 30);
}

/// Endpoint paths. Empty = not configured. Only [predict] and [chat] are
/// required in real mode; the others are skipped when empty.
class Endpoints {
  Endpoints._();

  static const String questionnaire =
      String.fromEnvironment('MINDUP_EP_QUESTIONNAIRE', defaultValue: '');
  static const String games =
      String.fromEnvironment('MINDUP_EP_GAMES', defaultValue: '');
  static const String predict =
      String.fromEnvironment('MINDUP_EP_PREDICT', defaultValue: '');
  static const String cognitiveAnalysis =
      String.fromEnvironment('MINDUP_EP_COGNITIVE', defaultValue: '');
  static const String recommendations =
      String.fromEnvironment('MINDUP_EP_RECOMMENDATIONS', defaultValue: '');
  static const String chat =
      String.fromEnvironment('MINDUP_EP_CHAT', defaultValue: '');
}

class AppStrings {
  AppStrings._();

  static const String disclaimer =
      'MindUp provides an experimental wellness assessment. It is not a '
      'medical or psychological diagnosis. If you are worried about your '
      'health, please speak with a qualified professional.';

  static const String mockBanner =
      'MOCK DATA – placeholder values for frontend development. They were NOT '
      'produced by the MindUp ML model, recommendation system or LLM.';
}
