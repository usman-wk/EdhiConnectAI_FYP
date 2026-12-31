import 'dart:math';
import '../models/emergency_request.dart';
import '../models/chatbot_reply.dart';
import 'welfare_knowledge_service.dart';
export '../models/chatbot_reply.dart';

class FraudAssessment {
  final double score;
  final String level;
  final List<String> reasons;

  const FraudAssessment({
    required this.score,
    required this.level,
    required this.reasons,
  });
}

class AITriageService {
  static FraudAssessment assessFraudRisk({
    required String description,
    required String userPhone,
    required RequestLocation location,
    List<EmergencyRequest> recentRequests = const [],
  }) {
    double risk = 0.0;
    final List<String> reasons = [];
    final text = description.trim().toLowerCase();

    final prankKeywords = [
      'prank',
      'joke',
      'just kidding',
      'fake',
      'testing',
      'dummy',
      'asdf',
      'lol',
      'haha',
      'troll',
      'fun call',
      'party',
      'boring',
    ];

    for (final pk in prankKeywords) {
      if (text.contains(pk)) {
        risk += 0.45;
        reasons.add('Description contains prank/test term "$pk"');
        break;
      }
    }

    if (RegExp(r'(.)\1{4,}').hasMatch(text)) {
      risk += 0.25;
      reasons.add('Repetitive character sequence / keyboard mash detected');
    }

    if (text.isNotEmpty && text.length < 4) {
      risk += 0.15;
      reasons.add('Vague description (< 4 characters)');
    }

    final cleanPhone = userPhone.replaceAll(RegExp(r'[^0-9]'), '');
    final dummyPatterns = [
      '0000000000',
      '123456789',
      '1111111111',
      '03000000000',
      '03333333333',
      '03123456789',
    ];

    if (dummyPatterns.any((p) => cleanPhone.contains(p))) {
      risk += 0.40;
      reasons.add('Contact phone exhibits dummy or sequential number pattern');
    } else if (cleanPhone.isNotEmpty && cleanPhone.length < 10) {
      risk += 0.20;
      reasons.add('Contact phone number is incomplete (< 10 digits)');
    }

    final lat = location.latitude;
    final lng = location.longitude;
    if (lat == 0.0 && lng == 0.0) {
      risk += 0.25;
      reasons.add('Coordinates missing / Null Island location (0, 0)');
    } else if (lat < 23.5 || lat > 37.8 || lng < 60.5 || lng > 77.5) {
      risk += 0.40;
      reasons.add(
        'Coordinates located outside regional operational jurisdiction',
      );
    }

    final now = DateTime.now();
    final recentFromSamePhone = recentRequests.where((r) {
      if (r.status == 'Cancelled' || r.status == 'Completed') return false;
      final matchPhone =
          r.userPhone.isNotEmpty &&
          cleanPhone.isNotEmpty &&
          r.userPhone.replaceAll(RegExp(r'[^0-9]'), '') == cleanPhone;
      final createdAt = r.createdAt ?? now;
      final ageMinutes = now.difference(createdAt).inMinutes.abs();
      return matchPhone && ageMinutes <= 10;
    }).length;

    if (recentFromSamePhone >= 2) {
      risk += 0.35;
      reasons.add(
        'High submission velocity ($recentFromSamePhone unclosed requests in last 10 mins)',
      );
    }

    final normalizedScore = risk.clamp(0.0, 1.0);
    final String level = normalizedScore >= 0.55
        ? 'High'
        : (normalizedScore >= 0.30 ? 'Medium' : 'Low');

    return FraudAssessment(
      score: double.parse(normalizedScore.toStringAsFixed(2)),
      level: level,
      reasons: reasons,
    );
  }

  static String classifyPriority({
    required String emergencyType,
    required String description,
  }) {
    final text = '${emergencyType.toLowerCase()} ${description.toLowerCase()}';

    final criticalKeywords = [
      'unconscious',
      'not breathing',
      'no pulse',
      'cardiac',
      'heart attack',
      'heavy bleeding',
      'severe bleeding',
      'fire explosion',
      'blast',
      'head trauma',
      'head injury',
      'drowning',
      'electrocution',
      'choking',
      'critical',
      'fatal',
      'collapsed',
    ];

    for (final kw in criticalKeywords) {
      if (text.contains(kw)) {
        return 'Critical P1';
      }
    }

    final urgentKeywords = [
      'fracture',
      'broken bone',
      'burn',
      'chest pain',
      'asthma',
      'breathlessness',
      'poison',
      'bleeding',
      'collision',
      'accident',
      'maternity',
      'labour',
      'high fever',
    ];

    for (final kw in urgentKeywords) {
      if (text.contains(kw)) {
        return 'Urgent P2';
      }
    }

    return 'Standard P3';
  }

  static EmergencyRequest? detectDuplicate({
    required RequestLocation newLoc,
    required List<EmergencyRequest> activeRequests,
  }) {
    final now = DateTime.now();

    for (final req in activeRequests) {
      if (req.status == 'Completed' || req.status == 'Cancelled') continue;

      final createdAt = req.createdAt ?? now;
      final diffMinutes = now.difference(createdAt).inMinutes.abs();

      if (diffMinutes <= 20) {
        final distanceKm = _calculateDistance(
          newLoc.latitude,
          newLoc.longitude,
          req.location.latitude,
          req.location.longitude,
        );

        if (distanceKm <= 0.15) {
          return req;
        }
      }
    }

    return null;
  }

  static double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    if (lat1 == 0.0 || lon1 == 0.0 || lat2 == 0.0 || lon2 == 0.0) return 999.0;

    const double earthRadiusKm = 6371.0;
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) *
            cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadiusKm * c;
  }

  static double _degreesToRadians(double degrees) => degrees * (pi / 180.0);

  static ChatbotReply getChatbotResponse(
    String message, {
    List<String> history = const [],
  }) => WelfareKnowledgeService.answer(message, history: history);
}
