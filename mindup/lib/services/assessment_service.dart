import '../core/constants/app_constants.dart';
import '../models/assessment_model.dart';
import 'api_service.dart';

class AssessmentService {
  AssessmentService(this._api);
  final ApiService _api;

  /// Submits questionnaire answers. Skipped in mock mode or when the endpoint
  /// is not configured.
  Future<void> submit(Assessment assessment) async {
    if (AppConfig.useMockBackend || Endpoints.questionnaire.isEmpty) return;
    await _api.postJson(Endpoints.questionnaire, assessment.toJson());
  }
}
