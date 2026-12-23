// Source contract: English failed sign-in copy uses Retry, not Try again.
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/auth/sign_in_errors.dart';

const _retryCodes = [
  'provider_invalid',
  'sign_in_invalid',
  'network',
  'timeout',
  'email_invalid',
  'server',
  'unknown',
];

void main() {
  test('English failed sign-in messages say Retry', () {
    for (final code in _retryCodes) {
      final text = signInErrorText(code, 'en');
      expect(text, contains('Retry'), reason: code);
      expect(
        text.toLowerCase(),
        isNot(contains('try again')),
        reason: code,
      );
    }
  });

  test('rate-limit wait copy still says try again', () {
    expect(
      signInErrorText('rate_limited', 'en'),
      'Too many tries. Wait a minute, then try again.',
    );
  });

  test('Arabic sign-in error copy is unchanged', () {
    expect(
      signInErrorText('provider_invalid', 'ar'),
      'تعذّر إكمال تسجيل الدخول بهذا الحساب. حاول مجددًا أو استخدم رابط البريد.',
    );
    expect(
      signInErrorText('rate_limited', 'ar'),
      'محاولات كثيرة. انتظر دقيقة ثم حاول مجددًا.',
    );
  });
}