import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/age_policy_provider.dart';

enum GuardianStatus {
  /// No way to reach a guardian exists. Nothing was sent or stored.
  unavailable,
  needsContact,
  invalidContact,
  pending,
  consented,
  failed,
}

/// Server side of pre-account guardian consent.
abstract class GuardianGateway {
  bool get isAvailable;
  Future<GuardianStatus> requestConsent(String contact);
  Future<GuardianStatus> status();
}

/// The backend has no consent endpoint before an account exists.
class UnavailableGuardianGateway implements GuardianGateway {
  const UnavailableGuardianGateway();
  @override
  bool get isAvailable => false;
  @override
  Future<GuardianStatus> requestConsent(String contact) async =>
      GuardianStatus.unavailable;
  @override
  Future<GuardianStatus> status() async => GuardianStatus.unavailable;
}

/// Holds a child learner until a guardian's consent is recorded.
///
/// The contact goes straight to the gateway and is never stored on device.
class GuardianFlowService {
  GuardianFlowService(this._gateway);
  final GuardianGateway _gateway;
  GuardianStatus _status = GuardianStatus.needsContact;

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');

  GuardianStatus get current =>
      _gateway.isAvailable ? _status : GuardianStatus.unavailable;

  /// Only recorded consent opens the flow.
  bool get mayContinue => current == GuardianStatus.consented;

  /// Social stays closed for a child in every state.
  bool get socialBlocked => true;

  Future<GuardianStatus> refresh() => _run(_gateway.status);

  Future<GuardianStatus> request(String contact) async {
    if (!_gateway.isAvailable) return GuardianStatus.unavailable;
    final value = contact.trim();
    if (!_email.hasMatch(value)) return GuardianStatus.invalidContact;
    return _run(() => _gateway.requestConsent(value));
  }

  Future<GuardianStatus> _run(Future<GuardianStatus> Function() call) async {
    if (!_gateway.isAvailable) return GuardianStatus.unavailable;
    try {
      _status = await call();
    } on Exception {
      _status = GuardianStatus.failed;
    }
    return _status;
  }

  /// True when the server refused a social call on age grounds.
  static bool isServerRejection(Object? body) {
    if (isAgeRestrictedResponseBody(body)) return true;
    if (body is! Map) return false;
    return const {
      'AGE_TIER_REQUIRED',
      'AGE_RESTRICTED',
      'GUARDIAN_CONSENT_REQUIRED',
    }.contains(body['code']);
  }
}

final guardianGatewayProvider = Provider<GuardianGateway>(
  (ref) => const UnavailableGuardianGateway(),
);

final guardianFlowServiceProvider = Provider<GuardianFlowService>(
  (ref) => GuardianFlowService(ref.watch(guardianGatewayProvider)),
);
