import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/core/errors/app_exceptions.dart' as app_errors;
import 'package:lingafriq/utils/error_handler.dart' hide ErrorBoundary;

void main() {
  const List<String> sharedFailedLoadPaths = <String>[
    'lib/utils/error_handler.dart',
    'lib/core/errors/app_exceptions.dart',
    'lib/widgets/screen_wrapper.dart',
    'lib/widgets/error_boundary.dart',
    'lib/widgets/global/error_recovery_widget.dart',
  ];

  const List<String> failedLoadRetrySentences = <String>[
    'Invalid data format. Please Retry.',
    'Request timed out. Please check your connection and Retry.',
    'Something went wrong. Please Retry.',
    'Something went wrong. Please check your connection and Retry.',
    'An unexpected error occurred. Please Retry.',
    'The app encountered an unexpected error. Please Retry.',
    'The request took too long. Please Retry.',
    'Unable to generate content. Please Retry.',
    'Please Retry or contact support if the problem persists.',
  ];

  test('shared failed-load copy says Retry, not Try again', () {
    final Map<String, String> sources = <String, String>{
      for (final String path in sharedFailedLoadPaths)
        path: File(path).readAsStringSync(),
    };

    for (final String sentence in failedLoadRetrySentences) {
      expect(
        sources.values.any((String source) => source.contains(sentence)),
        isTrue,
        reason: 'missing failed-load Retry sentence: $sentence',
      );
    }

    expect(
      sources['lib/widgets/error_boundary.dart'],
      contains("child: const Text('Retry')"),
    );
    expect(
      sources['lib/widgets/global/error_recovery_widget.dart'],
      contains("label: const Text('Retry')"),
    );
    expect(
      sources['lib/widgets/screen_wrapper.dart'],
      contains("'Something went wrong. Please Retry.'"),
    );
    expect(
      sources['lib/core/errors/app_exceptions.dart'],
      contains('Server error. Please try again later.'),
    );

    for (final MapEntry<String, String> entry in sources.entries) {
      final String stripped = entry.value.replaceAll(
        'Server error. Please try again later.',
        '',
      );
      expect(stripped, isNot(contains("'Try again'")), reason: entry.key);
      expect(stripped, isNot(contains("'Try Again'")), reason: entry.key);
      expect(stripped, isNot(contains('try again')), reason: entry.key);
      expect(stripped, contains('Retry'), reason: entry.key);
    }
  });

  test('ErrorHandler failed-request messages say Retry', () {
    expect(
      ErrorHandler.getUserFriendlyError(const FormatException('bad json')),
      'Invalid data format. Please Retry.',
    );
    expect(
      ErrorHandler.getUserFriendlyError(TimeoutException('timed out')),
      'Request timed out. Please check your connection and Retry.',
    );
    expect(
      ErrorHandler.getUserFriendlyError(Exception('   ')),
      'Something went wrong. Please Retry.',
    );
    expect(
      ErrorHandler.getUserFriendlyError(Exception('An error occurred')),
      'Something went wrong. Please check your connection and Retry.',
    );
    expect(
      ErrorHandler.getUserFriendlyError('not-an-exception'),
      'Something went wrong. Please Retry.',
    );
    expect(
      ErrorConverter.getUserMessage(ErrorConverter.toAppError(null)),
      'An unexpected error occurred. Please Retry.',
    );
  });

  test('ExceptionHandler failed-request copy says Retry and keeps later', () {
    expect(
      app_errors.ExceptionHandler.getUserFriendlyMessage(
        app_errors.TimeoutException('slow'),
      ),
      'The request took too long. Please Retry.',
    );
    expect(
      app_errors.ExceptionHandler.getUserFriendlyMessage(
        app_errors.ContentGenerationException('empty'),
      ),
      'Unable to generate content. Please Retry.',
    );

    final app_errors.AppException serverError =
        app_errors.ExceptionHandler.handleError(
      DioException(
        requestOptions: RequestOptions(path: '/load'),
        type: DioExceptionType.badResponse,
        response: Response<void>(
          requestOptions: RequestOptions(path: '/load'),
          statusCode: 500,
        ),
      ),
    );
    expect(serverError.message, 'Server error. Please try again later.');
    expect(
      app_errors.ExceptionHandler.getUserFriendlyMessage(serverError),
      'Server error. Please try again later.',
    );
  });
}
