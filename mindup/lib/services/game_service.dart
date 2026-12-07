import '../core/constants/app_constants.dart';
import '../models/game_result_model.dart';
import 'api_service.dart';

class GameService {
  GameService(this._api);
  final ApiService _api;

  static Map<String, dynamic> toJson({
    StroopResult? stroop,
    NBackResult? nBack,
    PvtResult? pvt,
    EmotionResult? emotion,
  }) =>
      {
        'stroop': stroop?.toJson(),
        'n_back': nBack?.toJson(),
        'pvt': pvt?.toJson(),
        'emotion_regulation_activity': emotion?.toJson(),
      };

  /// Skipped in mock mode or when the endpoint is not configured.
  Future<void> submit(Map<String, dynamic> results) async {
    if (AppConfig.useMockBackend || Endpoints.games.isEmpty) return;
    await _api.postJson(Endpoints.games, results);
  }
}
