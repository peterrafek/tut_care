import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/cache/local_user_data.dart';
import 'package:tut_care/core/cache/profile_store.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/cache/terms_consent_store.dart';
import 'package:tut_care/presention/auth/terms/terms_data/terms_document.dart';
import 'package:tut_care/presention/auth/terms/views_model/terms_cubit.dart';
import 'package:tut_care/presention/auth/terms/views_model/terms_intent.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferencesHelper preferences;
  late TermsConsentStore store;

  Future<void> start([Map<String, Object> stored = const {}]) async {
    SharedPreferences.setMockInitialValues(stored);
    preferences = SharedPreferencesHelper(
      await SharedPreferences.getInstance(),
    );
    store = TermsConsentStore(preferences);
  }

  final now = DateTime.utc(2026, 12, 31, 15, 45, 30);
  TermsCubit cubit() {
    final cubit = TermsCubit(store, () => now);
    addTearDown(cubit.close);
    return cubit;
  }

  setUp(start);

  test('someone new starts unchecked, and accepting does nothing yet',
      () async {
    final c = cubit();
    expect(c.state.agreed, isFalse);
    await c.doIntent(intent: const AcceptTermsIntent());
    expect(c.state.accepted, isFalse);
    expect(store.consent, isNull);
  });

  test('accepting saves the version, the date and the time', () async {
    final c = cubit();
    await c.doIntent(intent: const ToggleAgreedIntent());
    expect(store.consent, isNull, reason: 'the checkbox alone saves nothing');
    await c.doIntent(intent: const AcceptTermsIntent());
    expect(c.state.accepted, isTrue);
    expect(store.consent, (version: '1.0', acceptedAt: now));

    // Still there when the app starts again.
    final stored = await SharedPreferences.getInstance();
    expect(stored.getString('termsAcceptedVersion'), '1.0');
    expect(stored.getString('termsAcceptedAt'), '2026-12-31T15:45:30.000Z');
    expect(cubit().state.agreed, isTrue);
  });

  test('a local time is saved as the same moment in UTC', () async {
    final local = DateTime(2026, 12, 31, 17, 45);
    await store.accept('1.0', local);
    expect(store.consent!.acceptedAt.isUtc, isTrue);
    expect(store.consent!.acceptedAt.isAtSameMomentAs(local), isTrue);
  });

  test('accepting the same version again keeps the first date', () async {
    await store.accept('1.0', DateTime.utc(2026, 12, 1));
    final c = cubit();
    expect(c.state.agreed, isTrue);
    await c.doIntent(intent: const AcceptTermsIntent());
    expect(c.state.accepted, isTrue);
    expect(store.consent!.acceptedAt, DateTime.utc(2026, 12, 1));
  });

  test('another accepted version does not count', () async {
    await store.accept('0.9', DateTime.utc(2026, 1, 1));
    final c = cubit();
    expect(c.state.agreed, isFalse);
    await c.doIntent(intent: const ToggleAgreedIntent());
    await c.doIntent(intent: const AcceptTermsIntent());
    expect(store.consent, (version: '1.0', acceptedAt: now));
  });

  test('a damaged date counts as not accepted', () async {
    await start({'termsAcceptedVersion': '1.0', 'termsAcceptedAt': 'x'});
    expect(store.consent, isNull);
    expect(cubit().state.agreed, isFalse);
  });

  test('the consent goes with the person when the session ends', () async {
    await store.accept('1.0', now);
    await LocalUserData(preferences, ProfileStore(preferences)).clear();
    expect(store.consent, isNull);
  });

  test('sections open and close one by one', () async {
    final c = cubit();
    await c.doIntent(intent: const ToggleSectionIntent(2));
    await c.doIntent(intent: const ToggleSectionIntent(5));
    expect(c.state.openSections, {2, 5});
    await c.doIntent(intent: const ToggleSectionIntent(2));
    expect(c.state.openSections, {5});
  });

  test('Arabic gets the official text, other languages the English one',
      () async {
    final ar = await TermsDocument.load('ar');
    final de = await TermsDocument.load('de');
    expect(ar.effectiveDate, startsWith('تاريخ السريان'));
    expect(de.effectiveDate, startsWith('Effective date'));
  });
}
