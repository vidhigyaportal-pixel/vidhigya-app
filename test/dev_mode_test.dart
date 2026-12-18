import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vidhigya/core/config/app_config.dart';
import 'package:vidhigya/core/dev/dev_credentials.dart';
import 'package:vidhigya/core/dev/mock_backend/mock_server_logic.dart';
import 'package:vidhigya/core/dev/mock_backend/mock_supabase_http_client.dart';
import 'package:vidhigya/core/storage/preferences.dart';
import 'package:vidhigya/features/auth/data/auth_repository.dart';
import 'package:vidhigya/features/courses/data/models/course.dart';
import 'package:vidhigya/features/enrollments/data/models/enrollment.dart';
import 'package:vidhigya/features/live/data/models/live_class.dart';

/// Development mode is the default for debug/test builds; these tests drive
/// the real Supabase client library against the local mock backend.
void main() {
  test('development mode is active for non-release builds by default', () {
    expect(AppConfig.isDevelopmentMode, isTrue);
    expect(AppConfig.devAuthEnabled, isTrue);
  });

  group('DevCredentials', () {
    test('accepts the static number in common formats', () {
      expect(DevCredentials.isDevPhone('9549534401'), isTrue);
      expect(DevCredentials.isDevPhone('+91 95495 34401'), isTrue);
      expect(DevCredentials.isDevPhone('919549534401'), isTrue);
    });

    test('rejects every other number', () {
      expect(DevCredentials.isDevPhone('9549534400'), isFalse);
      expect(DevCredentials.isDevPhone('8302600000'), isFalse);
      expect(DevCredentials.isDevPhone('954953'), isFalse);
    });
  });

  group('AuthRepository static OTP rules', () {
    late AuthRepository repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      dotenv.testLoad(fileInput: '');
      repo = AuthRepository(await Prefs.create());
    });

    test('Get OTP rejects a number other than the test number', () {
      expect(
        repo.sendPhoneOtp(phone: '9876543210'),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('not enabled in development mode'),
          ),
        ),
      );
    });

    test('Verify rejects a wrong OTP for the test number', () {
      expect(
        repo.verifyPhoneOtp(phone: DevCredentials.phone, token: '654321'),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Invalid OTP'),
          ),
        ),
      );
    });

    test('Verify rejects the right OTP for another number', () {
      expect(
        repo.verifyPhoneOtp(phone: '9876543210', token: DevCredentials.otp),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('Mock backend through the real Supabase client', () {
    late SupabaseClient client;

    setUp(() {
      client = SupabaseClient(
        MockSupabaseHttpClient.baseUrl,
        MockServerLogic.anonKey,
        httpClient: MockSupabaseHttpClient(),
        authOptions: const AuthClientOptions(
          autoRefreshToken: false,
          authFlowType: AuthFlowType.implicit,
        ),
      );
    });

    tearDown(() => client.dispose());

    Future<void> signIn() async {
      final res = await client.functions.invoke(
        'mobile-prpsms-verify-otp',
        body: {'phone': DevCredentials.phone, 'otp': DevCredentials.otp},
      );
      final data = res.data as Map;
      await client.auth.setSession(
        data['refresh_token'] as String,
        accessToken: data['access_token'] as String,
      );
    }

    test('static OTP produces a local session for the dev student', () async {
      expect(client.auth.currentUser, isNull);
      await signIn();
      expect(client.auth.currentUser?.id, DevCredentials.userId);
      expect(client.auth.currentSession?.isExpired, isFalse);
    });

    test('a wrong OTP is rejected by the mock OTP function', () async {
      expect(
        client.functions.invoke(
          'mobile-prpsms-verify-otp',
          body: {'phone': DevCredentials.phone, 'otp': '000000'},
        ),
        throwsA(isA<FunctionException>()),
      );
    });

    test('course catalogue parses into the app models', () async {
      final rows = await client
          .from('courses')
          .select('id, name, price, subjects_covered')
          .eq('is_published', true)
          .order('sort_order', ascending: true);
      final courses = rows.map(Course.fromJson).toList();
      expect(courses, isNotEmpty);
      expect(courses.first.id, 'c-jee');
      expect(courses.any((c) => c.price == 0), isTrue);
    });

    test('enrollments join their course with !inner', () async {
      await signIn();
      final rows = await client
          .from('enrollments')
          .select(
            'id, user_id, course_id, progress_percent, last_accessed_at, '
            'is_active, created_at, expires_at, '
            'courses!inner(name, subject, thumbnail_url, is_published)',
          )
          .eq('user_id', DevCredentials.userId)
          .eq('is_active', true)
          .or('expires_at.is.null,expires_at.gt.2020-01-01T00:00:00')
          .order('last_accessed_at', ascending: false);
      final enrollments = rows.map(Enrollment.fromJson).toList();
      expect(enrollments.length, 3);
      expect(enrollments.first.courseTitle, isNotEmpty);
    });

    test('live classes exclude cancelled sessions', () async {
      final rows = await client
          .from('live_classes')
          .select()
          .not('status', 'eq', 'cancelled')
          .order('starts_at');
      final classes = rows.map(LiveClass.fromJson).toList();
      expect(classes.any((c) => c.isLive), isTrue);
      expect(classes.any((c) => c.status == 'cancelled'), isFalse);
    });

    test('single() on a missing row reports PostgREST "no rows"', () async {
      expect(
        client.from('courses').select().eq('id', 'nope').single(),
        throwsA(isA<PostgrestException>()),
      );
      final none = await client
          .from('courses')
          .select()
          .eq('id', 'nope')
          .maybeSingle();
      expect(none, isNull);
    });

    test('taking a test: start, answer, submit, grade, rank', () async {
      await signIn();
      final created = await client
          .from('test_attempts')
          .insert({
            'user_id': DevCredentials.userId,
            'test_id': 't-calculus-practice',
            'status': 'in_progress',
            'answers': <String, dynamic>{},
          })
          .select('id, started_at')
          .single();
      final attemptId = created['id'] as String;

      // 2 correct MCQs, 1 wrong MCQ, 1 correct integer answer.
      await client
          .from('test_attempts')
          .update({
            'answers': {
              'q-math-1': {'selected': 1},
              'q-math-2': {'selected': 1},
              'q-math-3': {'selected': 0},
              'q-math-4': {'selected': '6'},
            },
            'status': 'submitted',
          })
          .eq('id', attemptId);
      await client.rpc(
        'submit_test_attempt',
        params: {'_attempt_id': attemptId},
      );

      final bundle = await client.rpc(
        'get_test_result_bundle',
        params: {'_attempt_id': attemptId},
      ) as Map;
      final attempt = bundle['attempt'] as Map;
      expect(attempt['correct_answers'], 3);
      expect(attempt['score'], 4 + 4 - 1 + 4);
      expect((bundle['rank'] as Map)['released'], isTrue);

      final sheet = await client.rpc(
        'get_attempt_response_sheet',
        params: {'_attempt_id': attemptId},
      ) as Map;
      expect((sheet['questions'] as List).length, 4);
    });

    test('students cannot read the answer key column they do not select',
        () async {
      final rows = await client
          .from('test_questions')
          .select('id, question_text, options')
          .eq('test_id', 't-kinematics');
      expect(rows, isNotEmpty);
      expect(rows.first.containsKey('correct_answer'), isFalse);
    });

    test('duplicate enrollment returns unique violation 23505', () async {
      await signIn();
      expect(
        client.from('enrollments').insert({
          'user_id': DevCredentials.userId,
          'course_id': 'c-jee',
        }),
        throwsA(
          isA<PostgrestException>().having((e) => e.code, 'code', '23505'),
        ),
      );
    });
  });
}
