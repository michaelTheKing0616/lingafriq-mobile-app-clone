import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/culture_content_model.dart';

Map<String, dynamic> _backendArticle({Object? language}) {
  return <String, dynamic>{
    '_id': 'culture-1',
    'title': 'Stored harvest story',
    'excerpt': 'A stored excerpt',
    'content': 'Stored body',
    'category': 'history',
    'published_date': '2024-01-15T00:00:00.000Z',
    if (language != null) 'language': language,
  };
}

Map<String, dynamic> _storedMap({Object? language}) {
  return <String, dynamic>{
    'id': 'culture-1',
    'title': 'Stored harvest story',
    'description': 'A stored excerpt',
    'type': 'article',
    'content': 'Stored body',
    'publishDate': '2024-01-15T00:00:00.000Z',
    if (language != null) 'language': language,
  };
}

void _expectUnlabeled(String language) {
  expect(language, isEmpty);
  expect(language, isNot('English'));
  expect(language, isNot('Yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('General'));
  expect(language, isNot('Learner'));
  expect(language, isNot('User'));
  expect(language, isNot('pending'));
  expect(language, isNot('0'));
}

void main() {
  test('missing or blank API language stays empty and does not become English', () {
    final missing = CultureContent.fromBackendMap(_backendArticle());
    _expectUnlabeled(missing.language);

    final blank = CultureContent.fromBackendMap(_backendArticle(language: ''));
    _expectUnlabeled(blank.language);

    final whitespace =
        CultureContent.fromBackendMap(_backendArticle(language: '   '));
    _expectUnlabeled(whitespace.language);
  });

  test('stored English, Yoruba, and Hausa still load', () {
    expect(
      CultureContent.fromBackendMap(_backendArticle(language: 'English'))
          .language,
      'English',
    );
    expect(
      CultureContent.fromBackendMap(_backendArticle(language: 'Yoruba')).language,
      'Yoruba',
    );
    expect(
      CultureContent.fromBackendMap(_backendArticle(language: 'yoruba')).language,
      'yoruba',
    );
    expect(
      CultureContent.fromBackendMap(_backendArticle(language: 'yo')).language,
      'yo',
    );
    expect(
      CultureContent.fromBackendMap(_backendArticle(language: 'Hausa')).language,
      'Hausa',
    );
  });

  test('fromMap missing language still stays empty', () {
    final missing = CultureContent.fromMap(_storedMap());
    _expectUnlabeled(missing.language);

    final blank = CultureContent.fromMap(_storedMap(language: ''));
    _expectUnlabeled(blank.language);
  });
}
