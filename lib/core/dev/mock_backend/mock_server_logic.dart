import 'dart:convert';
import 'dart:math';

import '../dev_credentials.dart';
import 'mock_database.dart';

/// Result of a mock RPC / edge-function call.
class MockResult {
  const MockResult(this.status, this.body);
  final int status;
  final Object? body;

  static MockResult ok(Object? body) => MockResult(200, body);
  static MockResult error(int status, String message) =>
      MockResult(status, {'error': message, 'message': message});
}

/// Server-side behaviour of the development backend: Postgres RPCs, edge
/// functions and GoTrue sessions, implemented against [MockDatabase].
class MockServerLogic {
  MockServerLogic(this.db);
  final MockDatabase db;

  // ── Auth (GoTrue) ────────────────────────────────────────────────────────

  static const refreshToken = 'vidhigya-dev-refresh-token';
  static const _sessionLifetime = Duration(days: 30);

  Map<String, dynamic> userJson() {
    final profile = db
        .table('profiles')
        .where((r) => r['user_id'] == DevCredentials.userId)
        .firstOrNull;
    final created = profile?['created_at'] as String? ??
        DateTime.now().toUtc().toIso8601String();
    return {
      'id': DevCredentials.userId,
      'aud': 'authenticated',
      'role': 'authenticated',
      'email': '',
      'phone': '91${DevCredentials.phone}',
      'phone_confirmed_at': created,
      'confirmed_at': created,
      'last_sign_in_at': DateTime.now().toUtc().toIso8601String(),
      'app_metadata': {
        'provider': 'phone',
        'providers': ['phone'],
      },
      'user_metadata': {
        'full_name': profile?['full_name'] ?? DevCredentials.name,
        'phone': DevCredentials.phone,
      },
      'identities': <Object>[],
      'created_at': created,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  Map<String, dynamic> sessionJson() {
    final now = DateTime.now().toUtc();
    final exp = now.add(_sessionLifetime);
    return {
      'access_token': _unsignedJwt({
        'sub': DevCredentials.userId,
        'aud': 'authenticated',
        'role': 'authenticated',
        'phone': '91${DevCredentials.phone}',
        'iat': now.millisecondsSinceEpoch ~/ 1000,
        'exp': exp.millisecondsSinceEpoch ~/ 1000,
        'iss': 'vidhigya-dev-mock',
      }),
      'token_type': 'bearer',
      'expires_in': _sessionLifetime.inSeconds,
      'expires_at': exp.millisecondsSinceEpoch ~/ 1000,
      'refresh_token': refreshToken,
      'user': userJson(),
    };
  }

  /// A structurally valid JWT (header.payload.signature) that is NOT signed —
  /// it is only ever read by the local mock backend.
  static String _unsignedJwt(Map<String, dynamic> payload) {
    String enc(Object o) =>
        base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
    return '${enc({'alg': 'HS256', 'typ': 'JWT'})}.${enc(payload)}.'
        '${base64Url.encode(utf8.encode('dev')).replaceAll('=', '')}';
  }

  static String get anonKey =>
      _unsignedJwt({'role': 'anon', 'iss': 'vidhigya-dev-mock'});

  // ── Edge functions ───────────────────────────────────────────────────────

  MockResult invokeFunction(String name, Map<String, dynamic> body) {
    switch (name) {
      case 'prpsms-send-otp':
        if (!DevCredentials.isDevPhone('${body['phone'] ?? ''}')) {
          return MockResult.error(
            400,
            'Only the development test number can sign in.',
          );
        }
        return MockResult.ok({'success': true, 'dev_mode': true});

      case 'mobile-prpsms-verify-otp':
        if (!DevCredentials.isDevPhone('${body['phone'] ?? ''}')) {
          return MockResult.error(400, 'Invalid OTP');
        }
        if ('${body['otp'] ?? ''}' != DevCredentials.otp) {
          return MockResult.error(400, 'Invalid OTP');
        }
        return MockResult.ok(sessionJson());

      case 'mobile-complete-registration':
        _updateProfile(body);
        return MockResult.ok(sessionJson());

      case 'mobile-complete-profile':
        _updateProfile(body);
        return MockResult.ok({'success': true});

      case 'get-download-url':
        return MockResult.ok({'signedUrl': body['fileUrl']});

      default:
        return MockResult.error(
          404,
          'Function "$name" is not available in development mode.',
        );
    }
  }

  void _updateProfile(Map<String, dynamic> body) {
    final profile = db
        .table('profiles')
        .where((r) => r['user_id'] == DevCredentials.userId)
        .firstOrNull;
    if (profile == null) return;
    for (final key in const [
      'full_name',
      'class_level',
      'target_exam',
      'dob',
      'centre_id',
    ]) {
      if (body[key] != null) profile[key] = body[key];
    }
  }

  // ── RPCs ─────────────────────────────────────────────────────────────────

  MockResult rpc(String name, Map<String, dynamic> params) {
    switch (name) {
      case 'submit_test_attempt':
        final attempt = db.findById('test_attempts', params['_attempt_id']);
        if (attempt == null) return MockResult.error(404, 'Attempt not found');
        gradeAttempt(attempt);
        return MockResult.ok(attempt['score']);

      case 'get_test_rank':
        final attempt = db.findById('test_attempts', params['_attempt_id']);
        if (attempt == null) return MockResult.ok(null);
        return MockResult.ok(_rankFor(attempt));

      case 'get_test_result_bundle':
        final attempt = db.findById('test_attempts', params['_attempt_id']);
        if (attempt == null) return MockResult.error(404, 'Attempt not found');
        final test = db.findById('tests', attempt['test_id']);
        final subjectsMax = <String, Map<String, dynamic>>{};
        for (final q in _questionsFor(attempt['test_id'])) {
          final subject = q['subject'] as String? ?? 'General';
          final info = subjectsMax.putIfAbsent(
            subject,
            () => {'total': 0, 'max_score': 0.0},
          );
          info['total'] = (info['total'] as int) + 1;
          info['max_score'] =
              (info['max_score'] as double) + _num(q['marks_correct'], 4);
        }
        return MockResult.ok({
          'attempt': attempt,
          'test': test,
          'subjects_max': subjectsMax,
          'rank': _rankFor(attempt),
        });

      case 'get_attempt_response_sheet':
        final attempt = db.findById('test_attempts', params['_attempt_id']);
        if (attempt == null) return MockResult.error(404, 'Attempt not found');
        final answers = (attempt['answers'] as Map?) ?? const {};
        return MockResult.ok({
          'released': true,
          'score': attempt['score'],
          'metadata': attempt['metadata'],
          'questions': [
            for (final q in _questionsFor(attempt['test_id']))
              {...q, 'selected': _selected(answers[q['id']])},
          ],
        });

      case 'can_reattempt_test':
        return MockResult.ok(
          db.table('test_reattempt_requests').any(
            (r) =>
                r['user_id'] == params['_user_id'] &&
                r['test_id'] == params['_test_id'] &&
                r['status'] == 'approved' &&
                r['consumed_at'] == null,
          ),
        );

      case 'is_phone_registered':
        final phone = '${params['p_phone'] ?? ''}';
        return MockResult.ok(DevCredentials.isDevPhone(phone));

      default:
        return MockResult.error(
          404,
          'RPC "$name" is not available in development mode.',
        );
    }
  }

  /// Grades an attempt against the stored answer key and writes score,
  /// correct count and per-question metadata — what `submit_test_attempt`
  /// does on the real backend.
  void gradeAttempt(Map<String, dynamic> attempt) {
    final questions = _questionsFor(attempt['test_id']);
    final answers = (attempt['answers'] as Map?) ?? const {};
    final previous = (attempt['metadata'] as Map?) ?? const {};

    double score = 0;
    var correctCount = 0;
    var attemptedCount = 0;
    final subjectScores = <String, double>{};
    final metas = <Map<String, dynamic>>[];

    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      final selected = _selected(answers[q['id']]);
      final attempted =
          selected != null && selected.toString().trim().isNotEmpty;
      final isCorrect = attempted && _isCorrect(q, selected);
      final maxMarks = _num(q['marks_correct'], 4);
      final marks = !attempted
          ? 0.0
          : isCorrect
          ? maxMarks
          : _num(q['marks_wrong'], -1);

      score += marks;
      if (attempted) attemptedCount++;
      if (isCorrect) correctCount++;
      final subject = q['subject'] as String? ?? 'General';
      subjectScores[subject] = (subjectScores[subject] ?? 0) + marks;

      metas.add({
        'question_id': q['id'],
        'subject': subject,
        'position': i,
        'attempted': attempted,
        'is_correct': isCorrect,
        'is_bonus': q['is_bonus'] == true,
        'marks': marks,
        'max_marks': maxMarks,
      });
    }

    attempt
      ..['score'] = score
      ..['correct_answers'] = correctCount
      ..['total_questions'] = questions.length
      ..['metadata'] = {
        ...previous,
        'total': questions.length,
        'correct': correctCount,
        'attempted': attemptedCount,
        'subjects': subjectScores,
        'questions': metas,
      };
  }

  List<Map<String, dynamic>> _questionsFor(Object? testId) {
    final list = db
        .table('test_questions')
        .where((q) => q['test_id'] == testId)
        .toList();
    list.sort(
      (a, b) => _num(a['position'], 0).compareTo(_num(b['position'], 0)),
    );
    return list;
  }

  static Object? _selected(Object? raw) => raw is Map ? raw['selected'] : raw;

  static bool _isCorrect(Map<String, dynamic> q, Object selected) {
    final key = q['correct_answer'];
    final type = (q['question_type'] as String? ?? 'mcq').toLowerCase();
    if (type == 'integer' || type == 'numerical' || type == 'fill_in_the_blank') {
      final a = num.tryParse(selected.toString().trim());
      final b = num.tryParse(key.toString().trim());
      if (a != null && b != null) return a == b;
      return selected.toString().trim() == key.toString().trim();
    }
    return int.tryParse(selected.toString()) == int.tryParse(key.toString());
  }

  /// Rank against a deterministic synthetic cohort of 180 students.
  Map<String, dynamic> _rankFor(Map<String, dynamic> attempt) {
    final questions = _questionsFor(attempt['test_id']);
    final maxScore = questions.fold<double>(
      0,
      (sum, q) => sum + _num(q['marks_correct'], 4),
    );
    final score = _num(attempt['score'], 0);

    var seed = 17;
    for (final c in '${attempt['test_id']}'.codeUnits) {
      seed = (seed * 31 + c) & 0x7fffffff;
    }
    final rnd = Random(seed);
    final peers = List<double>.generate(180, (_) {
      final r = pow(rnd.nextDouble(), 1.4).toDouble();
      return (maxScore * (0.95 * r - 0.05)).roundToDouble();
    });

    final better = peers.where((p) => p > score).length;
    final below = peers.where((p) => p < score).length;
    final all = [...peers, score];
    return {
      'released': true,
      'excluded': false,
      'release_at': null,
      'rank': better + 1,
      'total': all.length,
      'percentile': double.parse((below / peers.length * 100).toStringAsFixed(1)),
      'topper_score': all.reduce(max),
      'average_score': double.parse(
        (all.reduce((a, b) => a + b) / all.length).toStringAsFixed(1),
      ),
    };
  }

  static double _num(Object? v, num fallback) {
    if (v is num) return v.toDouble();
    return double.tryParse('${v ?? ''}') ?? fallback.toDouble();
  }
}
