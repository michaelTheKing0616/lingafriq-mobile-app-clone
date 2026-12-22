import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/hybrid_polie/model_router.dart';

void main() {
  test('dialogue tasks route to Gemini via the backend for Yoruba and English', () {
    expect(
      ModelRouter.routeTask(
        taskType: TaskType.conversation,
        language: 'yoruba',
        sourceLanguage: 'english',
      ),
      ModelType.gemini,
    );
    expect(
      ModelRouter.routeTask(
        taskType: TaskType.tutor,
        language: 'english',
        sourceLanguage: 'english',
      ),
      ModelType.gemini,
    );
    expect(
      ModelRouter.routeTask(
        taskType: TaskType.generalChat,
        language: 'french',
        sourceLanguage: 'english',
      ),
      ModelType.gemini,
    );
  });

  test('translation and pronunciation keep their specialist routes', () {
    expect(
      ModelRouter.routeTask(
        taskType: TaskType.translate,
        language: 'yoruba',
        sourceLanguage: 'english',
      ),
      ModelType.nllb200,
    );
    expect(
      ModelRouter.routeTask(
        taskType: TaskType.pronunciation,
        language: 'yoruba',
        sourceLanguage: 'english',
      ),
      ModelType.asrMfa,
    );
  });
}
