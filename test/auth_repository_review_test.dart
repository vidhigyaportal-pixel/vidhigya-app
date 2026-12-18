import 'package:vidhigya/core/config/app_config.dart';
import 'package:vidhigya/core/storage/preferences.dart';
import 'package:vidhigya/features/auth/data/auth_repository.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // The Play-review shortcut is production behaviour. In development mode
  // only the static dev number may sign in, so these run with
  // --dart-define=BACKEND=live.
  const skipInDevMode = AppConfig.isDevelopmentMode
      ? 'Production auth behaviour; run with --dart-define=BACKEND=live'
      : null;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dotenv.testLoad(fileInput: '');
  });

  test('Play review number skips SMS and accepts the fixed OTP', () async {
    final prefs = await Prefs.create();
    final repository = AuthRepository(prefs);

    await repository.sendPhoneOtp(phone: '8302600000');
    final hasCompletedProfile = await repository.verifyPhoneOtp(
      phone: '+918302600000',
      token: '123456',
    );

    expect(hasCompletedProfile, isTrue);
    expect(repository.isSignedIn, isTrue);
    expect(repository.currentUser()?.id, 'google-play-review-user');
    expect(prefs.phoneNumber, '+918302600000');
    expect(prefs.phoneSignedIn, isTrue);
    expect(prefs.profileSetupDone, isTrue);
    expect(prefs.userName, 'Demo Student');
    expect(prefs.userClass, '12');
    expect(prefs.userExam, 'IIT-JEE');
  }, skip: skipInDevMode);

  test('Play review number rejects every other OTP', () async {
    final prefs = await Prefs.create();
    final repository = AuthRepository(prefs);

    expect(
      repository.verifyPhoneOtp(phone: '8302600000', token: '654321'),
      throwsA(
        isA<Exception>().having(
          (error) => error.toString(),
          'message',
          contains('Invalid OTP'),
        ),
      ),
    );
    expect(repository.isSignedIn, isFalse);
  }, skip: skipInDevMode);
}
