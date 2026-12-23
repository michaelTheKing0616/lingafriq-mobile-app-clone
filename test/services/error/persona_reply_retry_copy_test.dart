import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/ai/persona_cognition/groq_two_pass_orchestrator.dart';
import 'package:lingafriq/services/error/typed_errors.dart';

const _personaFailedReplyMessage = 'The persona could not reply. Retry.';

void main() {
  test('failed persona reply copy uses Retry, not Try again', () {
    expect(personaUnavailable.message, _personaFailedReplyMessage);
    expect(
      personaUnavailable.message,
      isNot(contains('Try again')),
    );

    final err = PersonaTurnGatewayError.fromResponse(
      502,
      const {'error': 'persona_gateway_failed'},
    );
    expect(err.message, _personaFailedReplyMessage);

    final dioErr = PersonaTurnGatewayError.fromDio(
      DioException(
        requestOptions: RequestOptions(path: '/turn'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/turn'),
          statusCode: 502,
          data: const {'error': 'persona_gateway_unavailable'},
        ),
      ),
    );
    expect(dioErr.message, _personaFailedReplyMessage);

    for (final path in [
      'lib/services/error/typed_errors.dart',
      'lib/ai/persona_cognition/groq_two_pass_orchestrator.dart',
    ]) {
      final source = File(path).readAsStringSync();
      expect(source, contains(_personaFailedReplyMessage), reason: path);
      expect(
        source,
        isNot(contains('The persona could not reply. Try again.')),
        reason: path,
      );
    }
  });
}