import 'package:flutter_test/flutter_test.dart';
import 'package:android_calculator_flutter/features/calculator/domain/usecases/validate_expression_use_case.dart';
import 'package:android_calculator_flutter/features/calculator/domain/usecases/evaluate_expression_use_case.dart';
import 'package:android_calculator_flutter/features/calculator/domain/usecases/negate_value_use_case.dart';
import 'package:android_calculator_flutter/features/calculator/domain/entities/expression.dart';
import 'package:android_calculator_flutter/features/calculator/domain/entities/validation_result.dart';
import 'package:android_calculator_flutter/features/calculator/domain/entities/evaluation_result.dart';

/// Integration tests verifying that use cases work correctly after
/// refactoring to use string extensions.
///
/// These tests ensure that the extension-based implementations produce
/// the same results as the original implementations.
void main() {
  group('String Extensions Integration with Use Cases', () {
    group('ValidateExpressionUseCase with extension-based validation', () {
      late ValidateExpressionUseCase useCase;

      setUp(() {
        useCase = ValidateExpressionUseCase();
      });

      test('validates balanced parentheses using extensions', () {
        expect(useCase.execute('(2+3)*4'), isA<ValidationSuccess>());
        expect(useCase.execute('((2+3))'), isA<ValidationSuccess>());
        expect(useCase.execute('(a)*(b)'), isA<ValidationSuccess>());
      });

      test('detects unbalanced parentheses using extensions', () {
        final result1 = useCase.execute('((2+3)');
        expect(result1, isA<ValidationFailure>());
        expect((result1 as ValidationFailure).type,
            equals(ValidationErrorType.unmatchedParenthesis));

        final result2 = useCase.execute('2+3)');
        expect(result2, isA<ValidationFailure>());
        expect((result2 as ValidationFailure).type,
            equals(ValidationErrorType.unmatchedParenthesis));
      });

      test('detects consecutive operators using extensions', () {
        expect(useCase.execute('5++3'), isA<ValidationFailure>());
        expect(useCase.execute('5--3'), isA<ValidationFailure>());
        expect(useCase.execute('5*/3'), isA<ValidationFailure>());
      });

      test('allows negative exponents (^-) using extensions', () {
        expect(useCase.execute('2^-3'), isA<ValidationSuccess>());
        expect(useCase.execute('10^-2'), isA<ValidationSuccess>());
      });

      test('detects expression ending with operator using extensions', () {
        final operators = ['+', '-', '*', '/', '×', '÷', '^'];
        for (final op in operators) {
          final result = useCase.execute('5$op');
          expect(result, isA<ValidationFailure>(),
              reason: 'Expression ending with $op should be invalid');
          expect((result as ValidationFailure).type,
              equals(ValidationErrorType.endsWithOperator));
        }
      });

      test('detects expression starting with invalid operator using extensions',
          () {
        final invalidStart = ['+', '*', '/', '×', '÷', '^'];
        for (final op in invalidStart) {
          final result = useCase.execute('${op}5');
          expect(result, isA<ValidationFailure>(),
              reason: 'Expression starting with $op should be invalid');
          expect((result as ValidationFailure).type,
              equals(ValidationErrorType.startsWithOperator));
        }
      });

      test('allows unary minus at start using extensions', () {
        expect(useCase.execute('-5'), isA<ValidationSuccess>());
        expect(useCase.execute('-5+3'), isA<ValidationSuccess>());
      });

      test('validates all display operators correctly', () {
        final operators = ['+', '-', '*', '/', '×', '÷', '^'];
        for (final op in operators) {
          final result = useCase.execute('5${op}3');
          expect(result, isA<ValidationSuccess>(),
              reason: 'Expression with $op should be valid');
        }
      });
    });

    group('EvaluateExpressionUseCase with extension-based parsing', () {
      late EvaluateExpressionUseCase useCase;

      setUp(() {
        useCase = EvaluateExpressionUseCase();
      });

      test('evaluates expression with normalized operators (× to *)', () {
        final result = useCase.execute('6×2');
        expect(result, isA<EvaluationSuccess>());
        expect((result as EvaluationSuccess).value, equals(12.0));
      });

      test('evaluates expression with normalized operators (÷ to /)', () {
        final result = useCase.execute('12÷3');
        expect(result, isA<EvaluationSuccess>());
        expect((result as EvaluationSuccess).value, equals(4.0));
      });

      test('evaluates mixed Unicode and ASCII operators', () {
        final result = useCase.execute('6×2÷3+1-1');
        expect(result, isA<EvaluationSuccess>());
        expect((result as EvaluationSuccess).value, equals(4.0));
      });

      test('respects parentheses precedence using extension validation', () {
        final result = useCase.execute('(2+3)*4');
        expect(result, isA<EvaluationSuccess>());
        expect((result as EvaluationSuccess).value, equals(20.0));
      });

      test('handles nested parentheses correctly', () {
        final result = useCase.execute('((2+3)*4)+5');
        expect(result, isA<EvaluationSuccess>());
        expect((result as EvaluationSuccess).value, equals(25.0));
      });

      test('handles unary minus at start correctly', () {
        final result = useCase.execute('-5+3');
        expect(result, isA<EvaluationSuccess>());
        expect((result as EvaluationSuccess).value, equals(-2.0));
      });

      test('handles unary minus in parentheses correctly', () {
        // Use parentheses for unary minus after operator (10+-5 is invalid)
        final result = useCase.execute('10+(-5)');
        expect(result, isA<EvaluationSuccess>());
        expect((result as EvaluationSuccess).value, equals(5.0));
      });

      test('respects PEMDAS order of operations', () {
        // 2 + 3 * 4 = 2 + 12 = 14
        final result1 = useCase.execute('2+3*4');
        expect(result1, isA<EvaluationSuccess>());
        expect((result1 as EvaluationSuccess).value, equals(14.0));

        // 10 - 4 / 2 = 10 - 2 = 8
        final result2 = useCase.execute('10-4/2');
        expect(result2, isA<EvaluationSuccess>());
        expect((result2 as EvaluationSuccess).value, equals(8.0));

        // 2 ^ 3 + 1 = 8 + 1 = 9
        final result3 = useCase.execute('2^3+1');
        expect(result3, isA<EvaluationSuccess>());
        expect((result3 as EvaluationSuccess).value, equals(9.0));
      });

      test('handles power right-associativity correctly', () {
        // 2^3^2 = 2^9 = 512 (right-to-left)
        final result = useCase.execute('2^3^2');
        expect(result, isA<EvaluationSuccess>());
        expect((result as EvaluationSuccess).value, equals(512.0));
      });

      test('handles negative exponents correctly', () {
        // 10^-2 = 0.01
        final result = useCase.execute('10^-2');
        expect(result, isA<EvaluationSuccess>());
        expect((result as EvaluationSuccess).value, equals(0.01));
      });
    });

    group('NegateValueUseCase with extension-based negation detection', () {
      late NegateValueUseCase useCase;

      setUp(() {
        useCase = NegateValueUseCase();
      });

      test('negates positive number at cursor', () {
        final expression = Expression('5', 1);
        final result = useCase.execute(expression);
        expect(result.value, equals('-5'));
      });

      test('removes negation from negative number at start', () {
        final expression = Expression('-5', 2);
        final result = useCase.execute(expression);
        expect(result.value, equals('5'));
      });

      test('adds negation after + operator', () {
        final expression = Expression('3+5', 3);
        final result = useCase.execute(expression);
        expect(result.value, equals('3+-5'));
      });

      test('adds negation after * operator', () {
        final expression = Expression('3*5', 3);
        final result = useCase.execute(expression);
        expect(result.value, equals('3*-5'));
      });

      test('adds negation after opening parenthesis', () {
        final expression = Expression('(5', 2);
        final result = useCase.execute(expression);
        expect(result.value, equals('(-5'));
      });

      test('removes negation after + operator', () {
        final expression = Expression('3+-5', 4);
        final result = useCase.execute(expression);
        expect(result.value, equals('3+5'));
      });

      test('inserts minus in empty expression', () {
        final expression = Expression.empty();
        final result = useCase.execute(expression);
        expect(result.value, equals('-'));
      });

      test('handles Unicode operators for negation detection', () {
        // After × operator
        final expr1 = Expression('3×5', 3);
        final result1 = useCase.execute(expr1);
        expect(result1.value, equals('3×-5'));

        // After ÷ operator
        final expr2 = Expression('3÷5', 3);
        final result2 = useCase.execute(expr2);
        expect(result2.value, equals('3÷-5'));
      });
    });

    group('Expression entity static methods delegate to extensions', () {
      test('isOperator delegates correctly for display operators', () {
        expect(Expression.isOperator('+'), isTrue);
        expect(Expression.isOperator('-'), isTrue);
        expect(Expression.isOperator('*'), isTrue);
        expect(Expression.isOperator('/'), isTrue);
        expect(Expression.isOperator('×'), isTrue);
        expect(Expression.isOperator('÷'), isTrue);
        expect(Expression.isOperator('^'), isTrue);
      });

      test('isOperator delegates correctly for non-operators', () {
        expect(Expression.isOperator('5'), isFalse);
        expect(Expression.isOperator('('), isFalse);
        expect(Expression.isOperator(')'), isFalse);
        expect(Expression.isOperator('.'), isFalse);
      });

      test('isDigit delegates correctly for digits', () {
        for (var i = 0; i <= 9; i++) {
          expect(Expression.isDigit('$i'), isTrue,
              reason: 'Digit $i should be recognized');
        }
      });

      test('isDigit delegates correctly for non-digits', () {
        expect(Expression.isDigit('+'), isFalse);
        expect(Expression.isDigit('.'), isFalse);
        expect(Expression.isDigit('a'), isFalse);
      });

      test('isNumberChar delegates correctly for number characters', () {
        for (var i = 0; i <= 9; i++) {
          expect(Expression.isNumberChar('$i'), isTrue);
        }
        expect(Expression.isNumberChar('.'), isTrue);
      });

      test('isNumberChar delegates correctly for non-number characters', () {
        expect(Expression.isNumberChar('+'), isFalse);
        expect(Expression.isNumberChar('a'), isFalse);
        expect(Expression.isNumberChar('('), isFalse);
      });
    });

    group('End-to-end expression workflow', () {
      late ValidateExpressionUseCase validateUseCase;
      late EvaluateExpressionUseCase evaluateUseCase;
      late NegateValueUseCase negateUseCase;

      setUp(() {
        validateUseCase = ValidateExpressionUseCase();
        evaluateUseCase = EvaluateExpressionUseCase();
        negateUseCase = NegateValueUseCase();
      });

      test('complete workflow: validate, evaluate simple expression', () {
        const expression = '2+3*4';

        // Validate
        final validationResult = validateUseCase.execute(expression);
        expect(validationResult, isA<ValidationSuccess>());

        // Evaluate
        final evaluationResult = evaluateUseCase.execute(expression);
        expect(evaluationResult, isA<EvaluationSuccess>());
        expect((evaluationResult as EvaluationSuccess).value, equals(14.0));
      });

      test('complete workflow: negate, validate, evaluate', () {
        // Start with expression '5+3'
        var expression = Expression('5+3', 3);

        // Negate the 3 -> '5+-3'
        expression = negateUseCase.execute(expression);
        expect(expression.value, equals('5+-3'));

        // Validate
        final validationResult = validateUseCase.execute(expression.value);
        expect(validationResult, isA<ValidationFailure>(),
            reason: '5+-3 has consecutive operators');

        // Correct approach: use parentheses
        expression = Expression('5+(-3)', 6);
        final validationResult2 = validateUseCase.execute(expression.value);
        expect(validationResult2, isA<ValidationSuccess>());

        // Evaluate
        final evaluationResult = evaluateUseCase.execute(expression.value);
        expect(evaluationResult, isA<EvaluationSuccess>());
        expect((evaluationResult as EvaluationSuccess).value, equals(2.0));
      });

      test('complete workflow: Unicode operators end-to-end', () {
        const expression = '10×5÷2';

        // Validate
        final validationResult = validateUseCase.execute(expression);
        expect(validationResult, isA<ValidationSuccess>());

        // Evaluate
        final evaluationResult = evaluateUseCase.execute(expression);
        expect(evaluationResult, isA<EvaluationSuccess>());
        expect((evaluationResult as EvaluationSuccess).value, equals(25.0));
      });
    });
  });
}
