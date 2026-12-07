import 'package:flutter/foundation.dart';

import '../models/analysis_model.dart';
import '../models/assessment_model.dart';
import '../models/chat_message_model.dart';
import '../models/game_result_model.dart';
import '../services/analysis_service.dart';
import '../services/api_service.dart';
import '../services/chatbot_service.dart';

enum AnalysisStatus { idle, loading, success, error }

/// Single in-memory source of truth for the current assessment session.
class AssessmentSession extends ChangeNotifier {
  AssessmentSession({ApiService? api}) {
    final a = api ?? ApiService();
    _analysisService = AnalysisService(a);
    _chatService = ChatbotService(a);
  }

  late final AnalysisService _analysisService;
  late final ChatbotService _chatService;

  final Assessment assessment = Assessment();
  StroopResult? stroop;
  NBackResult? nBack;
  PvtResult? pvt;
  EmotionResult? emotion;

  AnalysisStatus analysisStatus = AnalysisStatus.idle;
  AnalysisBundle? bundle;
  String? analysisError;
  List<String> integrationGaps = const [];

  /// Exact dataset-named inputs sent to the model (null until built).
  Map<String, dynamic>? get modelFeatures {
    try {
      return AnalysisService.buildModelFeatures(
          assessment: assessment, stroop: stroop, nBack: nBack, pvt: pvt);
    } on IntegrationGapException {
      return null;
    }
  }

  final List<ChatMessage> messages = [];
  bool chatSending = false;
  String? _lastFailedText;

  int get completedGames => [stroop, nBack, pvt, emotion]
      .where((g) => g != null)
      .length;
  bool get allGamesDone => completedGames == 4;

  // ---- Updates: any change invalidates a previous analysis ----
  void updateAssessment(void Function(Assessment a) change) {
    change(assessment);
    _invalidate();
  }

  void setStroop(StroopResult r) {
    stroop = r;
    _invalidate();
  }

  void setNBack(NBackResult r) {
    nBack = r;
    _invalidate();
  }

  void setPvt(PvtResult r) {
    pvt = r;
    _invalidate();
  }

  void setEmotion(EmotionResult r) {
    emotion = r;
    _invalidate();
  }

  void _invalidate() {
    if (analysisStatus != AnalysisStatus.loading) {
      analysisStatus = AnalysisStatus.idle;
      bundle = null;
      analysisError = null;
      integrationGaps = const [];
      messages.clear();
      _lastFailedText = null;
    }
    notifyListeners();
  }

  // ---- Analysis ----
  void ensureAnalysis() {
    if (analysisStatus == AnalysisStatus.idle) runAnalysis();
  }

  Future<void> runAnalysis() async {
    if (analysisStatus == AnalysisStatus.loading) return;
    analysisStatus = AnalysisStatus.loading;
    analysisError = null;
    integrationGaps = const [];
    notifyListeners();
    try {
      bundle = await _analysisService.analyze(
        assessment: assessment,
        stroop: stroop,
        nBack: nBack,
        pvt: pvt,
        emotion: emotion,
      );
      analysisStatus = AnalysisStatus.success;
    } on IntegrationGapException catch (e) {
      integrationGaps = e.missing;
      analysisError = e.toString();
      analysisStatus = AnalysisStatus.error;
    } on ApiException catch (e) {
      analysisError = e.message;
      analysisStatus = AnalysisStatus.error;
    } catch (e) {
      analysisError = 'Something went wrong while analysing your results.';
      analysisStatus = AnalysisStatus.error;
    }
    notifyListeners();
  }

  // ---- Chat ----
  Map<String, dynamic> chatContext() => {
        'questionnaire': assessment.toJson(),
        'game_results': {
          'stroop': stroop?.toJson(),
          'n_back': nBack?.toJson(),
          'pvt': pvt?.toJson(),
          'emotion_regulation_activity': emotion?.toJson(),
        },
        if (bundle != null) 'stress_analysis': bundle!.analysis.toJson(),
        if (modelFeatures != null) 'model_features': modelFeatures,
        if (bundle != null)
          'recommendations':
              bundle!.recommendations.map((r) => r.toJson()).toList(),
        'is_mock': bundle?.isMock ?? false,
      };

  Future<void> sendChat(String text) async {
    final t = text.trim();
    if (t.isEmpty || chatSending) return;
    messages.add(ChatMessage(role: ChatRole.user, text: t));
    await _deliver(t);
  }

  Future<void> retryChat() async {
    final t = _lastFailedText;
    if (t == null || chatSending) return;
    if (messages.isNotEmpty && messages.last.isError) messages.removeLast();
    await _deliver(t);
  }

  Future<void> _deliver(String text) async {
    chatSending = true;
    notifyListeners();
    try {
      final history = messages.where((m) => !m.isError).toList();
      // History excludes the message being sent (sent separately).
      final prior = history.sublist(0, history.length - 1);
      final reply = await _chatService.send(
        message: text,
        history: prior,
        context: chatContext(),
      );
      messages.add(ChatMessage(
          role: ChatRole.assistant, text: reply.text, isMock: reply.isMock));
      _lastFailedText = null;
    } on ApiException catch (e) {
      _lastFailedText = text;
      messages.add(ChatMessage(
          role: ChatRole.assistant, text: e.message, isError: true));
    } catch (_) {
      _lastFailedText = text;
      messages.add(ChatMessage(
          role: ChatRole.assistant,
          text: 'Something went wrong. Please try again.',
          isError: true));
    }
    chatSending = false;
    notifyListeners();
  }

  // ---- Reset ----
  void reset() {
    assessment.clear();
    stroop = null;
    nBack = null;
    pvt = null;
    emotion = null;
    analysisStatus = AnalysisStatus.idle;
    bundle = null;
    analysisError = null;
    integrationGaps = const [];
    messages.clear();
    chatSending = false;
    _lastFailedText = null;
    notifyListeners();
  }
}
