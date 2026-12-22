import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/classroom/school_provisioning_screen.dart';

Widget _wrap(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => ProviderScope(child: MaterialApp(home: child)),
  );
}

class _FakeSchoolService extends SchoolProvisioningService {
  _FakeSchoolService(
    this._status, {
    this.failFirstLoad = false,
  });

  final SchoolProvisionStatus _status;
  final bool failFirstLoad;
  int loads = 0;
  int provisionCalls = 0;
  int? lastBirthYear;

  @override
  Future<SchoolProvisionStatus> fetchStatus(String classroomTribeId) async {
    loads += 1;
    if (failFirstLoad && loads == 1) {
      throw SchoolProvisioningException('load_failed');
    }
    return _status;
  }

  @override
  Future<bool> submitConsent({
    required String classroomTribeId,
    required String schoolName,
    required String authorityName,
    required String authorityTitle,
  }) async =>
      true;

  @override
  Future<bool> provisionStudent({
    required String classroomTribeId,
    required String studentLocalId,
    required String firstName,
    required int birthYear,
  }) async {
    provisionCalls += 1;
    lastBirthYear = birthYear;
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('missing student id and status stay unlabeled', () {
    final missing = SchoolProvisionStudentRow.fromJson(<String, dynamic>{});
    expect(missing.studentUserId, isNull);
    expect(missing.studentUserId, isNot(0));
    expect(missing.status, isNull);
    expect(missing.status, isNot('pending_consent'));
    expect(missing.firstName, isNull);

    final blank = SchoolProvisionStudentRow.fromJson(<String, dynamic>{
      'student_user_id': '  ',
      'status': '  ',
      'first_name': '  ',
    });
    expect(blank.studentUserId, isNull);
    expect(blank.status, isNull);
    expect(blank.firstName, isNull);

    final stored = SchoolProvisionStudentRow.fromJson(<String, dynamic>{
      'student_user_id': 42,
      'status': 'active',
      'first_name': 'Ngozi',
    });
    expect(stored.studentUserId, 42);
    expect(stored.status, 'active');
    expect(stored.firstName, 'Ngozi');

    final storedZero = SchoolProvisionStudentRow.fromJson(<String, dynamic>{
      'student_user_id': 0,
      'status': 'pending_consent',
    });
    expect(storedZero.studentUserId, 0);
    expect(storedZero.status, 'pending_consent');
  });

  testWidgets('consent missing banner and 48dp save button', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _wrap(
        SchoolProvisioningScreen(
          classroomTribeId: 'abc123',
          classroomName: 'Yoruba 101',
          service: _FakeSchoolService(
            SchoolProvisionStatus(
              consentStatus: 'pending',
              students: [
                SchoolProvisionStudentRow(studentUserId: 7, status: 'pending_consent'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining(schoolConsentMissingTitle), findsOneWidget);
    final save = find.widgetWithText(FilledButton, 'Save consent');
    expect(save, findsOneWidget);
    expect(tester.getSize(save).height, greaterThanOrEqualTo(48));
  });

  testWidgets('active state lists stored learner fields without inventing Learner', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _wrap(
        SchoolProvisioningScreen(
          classroomTribeId: 'abc123',
          classroomName: 'Yoruba 101',
          service: _FakeSchoolService(
            SchoolProvisionStatus(
              consentStatus: 'active',
              authorityName: 'Mrs Adebayo',
              students: [
                SchoolProvisionStudentRow(
                  studentUserId: 42,
                  status: 'active',
                  firstName: 'Ngozi',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ngozi'), findsOneWidget);
    expect(find.text('active'), findsOneWidget);
    expect(find.text('Learner #42'), findsNothing);
    expect(find.textContaining('Learner #'), findsNothing);
    expect(find.text('Add learner'), findsOneWidget);
  });

  testWidgets(
    'missing student id, status, and invented Learner labels stay unlabeled',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _wrap(
          SchoolProvisioningScreen(
            classroomTribeId: 'abc123',
            classroomName: 'Yoruba 101',
            service: _FakeSchoolService(
              SchoolProvisionStatus(
                consentStatus: 'active',
                students: [
                  SchoolProvisionStudentRow.fromJson(<String, dynamic>{}),
                  SchoolProvisionStudentRow.fromJson(<String, dynamic>{
                    'student_user_id': '  ',
                    'status': '  ',
                  }),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Learner #0'), findsNothing);
      expect(find.textContaining('Learner #'), findsNothing);
      expect(find.text('Learner'), findsNothing);
      expect(find.text('pending consent'), findsNothing);
      expect(find.text('pending_consent'), findsNothing);
      expect(find.text('0'), findsNothing);
    },
  );

  testWidgets('stored student id still shows without inventing Learner', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _wrap(
        SchoolProvisioningScreen(
          classroomTribeId: 'abc123',
          classroomName: 'Yoruba 101',
          service: _FakeSchoolService(
            SchoolProvisionStatus(
              consentStatus: 'active',
              students: [
                SchoolProvisionStudentRow(studentUserId: 42, status: 'active'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('42'), findsOneWidget);
    expect(find.text('active'), findsOneWidget);
    expect(find.text('Learner #42'), findsNothing);
    expect(find.textContaining('Learner #'), findsNothing);
  });

  testWidgets('failed school-provisioning load shows Retry, not Try again', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final service = _FakeSchoolService(
      SchoolProvisionStatus(
        consentStatus: 'active',
        students: [
          SchoolProvisionStudentRow(
            studentUserId: 42,
            status: 'active',
            firstName: 'Ngozi',
          ),
        ],
      ),
      failFirstLoad: true,
    );

    await tester.pumpWidget(
      _wrap(
        SchoolProvisioningScreen(
          classroomTribeId: 'abc123',
          classroomName: 'Yoruba 101',
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Ngozi'), findsOneWidget);
    expect(service.loads, 2);
  });

  testWidgets('add learner refuses a missing birth year and does not invent one', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final service = _FakeSchoolService(
      SchoolProvisionStatus(
        consentStatus: 'active',
        students: const <SchoolProvisionStudentRow>[],
      ),
    );

    await tester.pumpWidget(
      _wrap(
        SchoolProvisioningScreen(
          classroomTribeId: 'abc123',
          classroomName: 'Yoruba 101',
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'local-1');
    await tester.enterText(find.byType(TextField).at(1), 'Ngozi');
    await tester.tap(find.text('Add learner'));
    await tester.pumpAndSettle();

    expect(service.provisionCalls, 0);
    expect(service.lastBirthYear, isNull);
    expect(service.lastBirthYear, isNot(DateTime.now().year - 10));
    expect(find.textContaining('Learner #'), findsNothing);
    expect(find.text('Learner'), findsNothing);
    expect(
      find.text('A stored or entered birth year is required to add a learner.'),
      findsOneWidget,
    );
  });

  testWidgets('add learner sends only an entered birth year', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final service = _FakeSchoolService(
      SchoolProvisionStatus(
        consentStatus: 'active',
        students: const <SchoolProvisionStudentRow>[],
      ),
    );

    await tester.pumpWidget(
      _wrap(
        SchoolProvisioningScreen(
          classroomTribeId: 'abc123',
          classroomName: 'Yoruba 101',
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'local-1');
    await tester.enterText(find.byType(TextField).at(1), 'Ngozi');
    await tester.enterText(find.byType(TextField).at(2), '2014');
    await tester.tap(find.text('Add learner'));
    await tester.pumpAndSettle();

    expect(service.provisionCalls, 1);
    expect(service.lastBirthYear, 2014);
    expect(service.lastBirthYear, isNot(DateTime.now().year - 10));
  });
}
