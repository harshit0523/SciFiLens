import 'package:flutter_test/flutter_test.dart';

import 'package:scifilens/data/catalog.dart';
import 'package:scifilens/data/quiz_bank.dart';

void main() {
  group('offline learning catalog', () {
    test('content IDs are unique within each collection', () {
      expect(movies.map((item) => item.id).toSet().length, movies.length);
      expect(concepts.map((item) => item.id).toSet().length, concepts.length);
      expect(scenarios.map((item) => item.id).toSet().length, scenarios.length);
      expect(
        experiments.map((item) => item.id).toSet().length,
        experiments.length,
      );
    });

    test('quiz answers reference an available option', () {
      for (final question in quizBank) {
        expect(
          question.answerIndex,
          inInclusiveRange(0, question.options.length - 1),
        );
        expect(question.explanation, isNotEmpty);
      }
    });

    test('hands-on activities include steps and a safety note', () {
      for (final experiment in experiments) {
        expect(experiment.procedure, isNotEmpty);
        expect(experiment.safety, isNotEmpty);
      }
    });
  });
}
