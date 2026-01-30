import 'package:flutter_test/flutter_test.dart';
import 'package:android_calculator_flutter/core/extensions/string_extensions.dart';

void main() {
  group('StringCharacterExtension', () {
    group('static constants', () {
      test('displayOperators contains all 7 operators', () {
        expect(StringCharacterExtension.displayOperators, hasLength(7));
        expect(
          StringCharacterExtension.displayOperators,
          containsAll(['+', '-', '*', '/', '×', '÷', '^']),
        );
      });

      test('calculationOperators contains 5 ASCII operators', () {
        expect(StringCharacterExtension.calculationOperators, hasLength(5));
        expect(
          StringCharacterExtension.calculationOperators,
          containsAll(['+', '-', '*', '/', '^']),
        );
      });

      test('unaryMinusPreceders contains all valid preceders', () {
        expect(StringCharacterExtension.unaryMinusPreceders, hasLength(7));
        expect(
          StringCharacterExtension.unaryMinusPreceders,
          containsAll(['+', '*', '/', '^', '×', '÷', '(']),
        );
      });
    });

    group('isOperator', () {
      // Parameterized test for all display operators
      final displayOperators = ['+', '-', '*', '/', '×', '÷', '^'];
      for (final op in displayOperators) {
        test('returns true for "$op"', () {
          expect(op.isOperator, isTrue, reason: 'Expected "$op" to be an operator');
        });
      }

      // Parameterized test for all digits
      for (var i = 0; i <= 9; i++) {
        test('returns false for digit "$i"', () {
          expect('$i'.isOperator, isFalse);
        });
      }

      test('returns false for parentheses', () {
        expect('('.isOperator, isFalse);
        expect(')'.isOperator, isFalse);
      });

      test('returns false for decimal point', () {
        expect('.'.isOperator, isFalse);
      });

      test('returns false for whitespace', () {
        expect(' '.isOperator, isFalse);
        expect('\t'.isOperator, isFalse);
      });

      test('returns false for letters', () {
        expect('a'.isOperator, isFalse);
        expect('Z'.isOperator, isFalse);
      });

      test('returns false for empty string', () {
        expect(''.isOperator, isFalse);
      });

      test('returns false for multi-character string', () {
        expect('++'.isOperator, isFalse);
        expect('+-'.isOperator, isFalse);
      });
    });

    group('isCalculationOperator', () {
      // ASCII operators should return true
      final asciiOperators = ['+', '-', '*', '/', '^'];
      for (final op in asciiOperators) {
        test('returns true for ASCII operator "$op"', () {
          expect(op.isCalculationOperator, isTrue);
        });
      }

      // Unicode operators should return false
      test('returns false for Unicode multiply "×"', () {
        expect('×'.isCalculationOperator, isFalse);
      });

      test('returns false for Unicode divide "÷"', () {
        expect('÷'.isCalculationOperator, isFalse);
      });

      test('returns false for digits', () {
        for (var i = 0; i <= 9; i++) {
          expect('$i'.isCalculationOperator, isFalse);
        }
      });
    });

    group('isDigit', () {
      // Parameterized test for all digits 0-9
      for (var i = 0; i <= 9; i++) {
        test('returns true for digit "$i"', () {
          expect('$i'.isDigit, isTrue);
        });
      }

      test('returns false for operators', () {
        for (final op in ['+', '-', '*', '/', '×', '÷', '^']) {
          expect(op.isDigit, isFalse);
        }
      });

      test('returns false for decimal point', () {
        expect('.'.isDigit, isFalse);
      });

      test('returns false for letters', () {
        expect('a'.isDigit, isFalse);
        expect('Z'.isDigit, isFalse);
      });

      test('returns false for empty string', () {
        expect(''.isDigit, isFalse);
      });

      test('returns false for multi-digit string', () {
        expect('12'.isDigit, isFalse);
        expect('123'.isDigit, isFalse);
      });
    });

    group('isNumberChar', () {
      // Digits should return true
      for (var i = 0; i <= 9; i++) {
        test('returns true for digit "$i"', () {
          expect('$i'.isNumberChar, isTrue);
        });
      }

      test('returns true for decimal point', () {
        expect('.'.isNumberChar, isTrue);
      });

      test('returns false for operators', () {
        for (final op in ['+', '-', '*', '/', '×', '÷', '^']) {
          expect(op.isNumberChar, isFalse);
        }
      });

      test('returns false for parentheses', () {
        expect('('.isNumberChar, isFalse);
        expect(')'.isNumberChar, isFalse);
      });

      test('returns false for letters', () {
        expect('a'.isNumberChar, isFalse);
      });
    });

    group('isDigitOrDecimal', () {
      test('is an alias for isNumberChar', () {
        // Both should return the same value for all inputs
        final testCases = ['0', '5', '9', '.', '+', 'a', '('];
        for (final input in testCases) {
          expect(
            input.isDigitOrDecimal,
            equals(input.isNumberChar),
            reason: 'isDigitOrDecimal should equal isNumberChar for "$input"',
          );
        }
      });
    });
  });

  group('ExpressionNormalizationExtension', () {
    group('normalizedForCalculation', () {
      test('converts × to *', () {
        expect('5×3'.normalizedForCalculation, equals('5*3'));
      });

      test('converts ÷ to /', () {
        expect('10÷2'.normalizedForCalculation, equals('10/2'));
      });

      test('converts both operators in expression', () {
        expect('5×3÷2'.normalizedForCalculation, equals('5*3/2'));
      });

      test('converts multiple occurrences', () {
        expect('2×3×4÷2÷1'.normalizedForCalculation, equals('2*3*4/2/1'));
      });

      test('leaves ASCII operators unchanged', () {
        expect('5*3/2'.normalizedForCalculation, equals('5*3/2'));
      });

      test('handles expression with no Unicode operators', () {
        expect('2+3-4'.normalizedForCalculation, equals('2+3-4'));
      });

      test('handles mixed ASCII and Unicode operators', () {
        expect('2+3×4-5÷2'.normalizedForCalculation, equals('2+3*4-5/2'));
      });

      test('handles empty string', () {
        expect(''.normalizedForCalculation, equals(''));
      });

      test('handles expression with parentheses', () {
        expect('(2×3)÷(4+1)'.normalizedForCalculation, equals('(2*3)/(4+1)'));
      });
    });

    group('withoutWhitespace', () {
      test('removes single space', () {
        expect('5 + 3'.withoutWhitespace, equals('5+3'));
      });

      test('removes multiple spaces', () {
        expect('5  +  3'.withoutWhitespace, equals('5+3'));
      });

      test('removes leading and trailing spaces', () {
        expect('  5+3  '.withoutWhitespace, equals('5+3'));
      });

      test('removes all spaces in complex expression', () {
        expect('( 2 + 3 ) * 4'.withoutWhitespace, equals('(2+3)*4'));
      });

      test('handles string with no spaces', () {
        expect('5+3'.withoutWhitespace, equals('5+3'));
      });

      test('handles empty string', () {
        expect(''.withoutWhitespace, equals(''));
      });

      test('handles string with only spaces', () {
        expect('   '.withoutWhitespace, equals(''));
      });
    });
  });

  group('ParenthesesValidationExtension', () {
    group('hasBalancedParentheses', () {
      test('returns true for simple balanced parentheses', () {
        expect('(2+3)'.hasBalancedParentheses, isTrue);
      });

      test('returns true for nested balanced parentheses', () {
        expect('((2+3))'.hasBalancedParentheses, isTrue);
        expect('(((2+3)))'.hasBalancedParentheses, isTrue);
      });

      test('returns true for multiple balanced groups', () {
        expect('(2+3)*(4+5)'.hasBalancedParentheses, isTrue);
        expect('(a)+(b)+(c)'.hasBalancedParentheses, isTrue);
      });

      test('returns true for complex nested expression', () {
        expect('((2+3)*4)+5'.hasBalancedParentheses, isTrue);
        expect('(a+(b*(c+d)))'.hasBalancedParentheses, isTrue);
      });

      test('returns true for expression without parentheses', () {
        expect('2+3'.hasBalancedParentheses, isTrue);
        expect('5'.hasBalancedParentheses, isTrue);
        expect(''.hasBalancedParentheses, isTrue);
      });

      test('returns false for missing closing parenthesis', () {
        expect('(2+3'.hasBalancedParentheses, isFalse);
        expect('((2+3)'.hasBalancedParentheses, isFalse);
        expect('(((2+3))'.hasBalancedParentheses, isFalse);
      });

      test('returns false for missing opening parenthesis', () {
        expect('2+3)'.hasBalancedParentheses, isFalse);
        expect('(2+3))'.hasBalancedParentheses, isFalse);
      });

      test('returns false for reversed parentheses', () {
        expect(')2+3('.hasBalancedParentheses, isFalse);
        expect(')(('.hasBalancedParentheses, isFalse);
      });

      test('returns false for closing before opening', () {
        expect(')('.hasBalancedParentheses, isFalse);
        expect('a)b(c'.hasBalancedParentheses, isFalse);
      });
    });

    group('parenthesesBalance', () {
      test('returns 0 for balanced parentheses', () {
        expect('(2+3)'.parenthesesBalance, equals(0));
        expect('((2+3))'.parenthesesBalance, equals(0));
        expect('(a)*(b)'.parenthesesBalance, equals(0));
      });

      test('returns positive for extra opening parentheses', () {
        expect('(2+3'.parenthesesBalance, equals(1));
        expect('((2+3)'.parenthesesBalance, equals(1));
        expect('(((2+3)'.parenthesesBalance, equals(2));
      });

      test('returns negative for extra closing parentheses', () {
        expect('2+3)'.parenthesesBalance, equals(-1));
        expect('(2+3))'.parenthesesBalance, equals(-1));
        expect('2+3)))'.parenthesesBalance, equals(-3));
      });

      test('returns 0 for expression without parentheses', () {
        expect('2+3'.parenthesesBalance, equals(0));
        expect(''.parenthesesBalance, equals(0));
      });

      test('counts balance even for reversed parentheses', () {
        // Note: )( has balance 0 but is still invalid
        expect(')('.parenthesesBalance, equals(0));
      });
    });

    group('parenthesesValidationError', () {
      test('returns null for valid expressions', () {
        expect('(2+3)'.parenthesesValidationError, isNull);
        expect('((2+3))'.parenthesesValidationError, isNull);
        expect('(a)*(b)'.parenthesesValidationError, isNull);
        expect('2+3'.parenthesesValidationError, isNull);
        expect(''.parenthesesValidationError, isNull);
      });

      test('returns error for missing closing parenthesis', () {
        expect(
          '(2+3'.parenthesesValidationError,
          equals('Unmatched opening parenthesis'),
        );
        expect(
          '((2+3)'.parenthesesValidationError,
          equals('Unmatched opening parenthesis'),
        );
      });

      test('returns error for missing opening parenthesis', () {
        expect(
          '2+3)'.parenthesesValidationError,
          equals('Unmatched closing parenthesis'),
        );
        expect(
          '(2+3))'.parenthesesValidationError,
          equals('Unmatched closing parenthesis'),
        );
      });

      test('returns error for closing before opening', () {
        expect(
          ')('.parenthesesValidationError,
          equals('Unmatched closing parenthesis'),
        );
        expect(
          ')2+3('.parenthesesValidationError,
          equals('Unmatched closing parenthesis'),
        );
      });
    });
  });

  group('OperatorPositionValidationExtension', () {
    group('endsWithOperator', () {
      // Parameterized test for all operators
      final operators = ['+', '-', '*', '/', '×', '÷', '^'];
      for (final op in operators) {
        test('returns true for expression ending with "$op"', () {
          expect('5$op'.endsWithOperator, isTrue);
        });
      }

      test('returns true for complex expression ending with operator', () {
        expect('2+3*4-'.endsWithOperator, isTrue);
        expect('(2+3)+'.endsWithOperator, isTrue);
      });

      test('returns false for expression ending with digit', () {
        expect('5+3'.endsWithOperator, isFalse);
        expect('2+3*4'.endsWithOperator, isFalse);
      });

      test('returns false for expression ending with )', () {
        expect('(5+3)'.endsWithOperator, isFalse);
      });

      test('returns false for empty string', () {
        expect(''.endsWithOperator, isFalse);
      });
    });

    group('startsWithInvalidOperator', () {
      // Invalid operators at start
      final invalidStartOperators = ['+', '*', '/', '×', '÷', '^'];
      for (final op in invalidStartOperators) {
        test('returns true for expression starting with "$op"', () {
          expect('${op}5'.startsWithInvalidOperator, isTrue);
        });
      }

      test('returns false for expression starting with "-" (unary minus)', () {
        expect('-5'.startsWithInvalidOperator, isFalse);
        expect('-5+3'.startsWithInvalidOperator, isFalse);
      });

      test('returns false for expression starting with digit', () {
        expect('5+3'.startsWithInvalidOperator, isFalse);
      });

      test('returns false for expression starting with (', () {
        expect('(5+3)'.startsWithInvalidOperator, isFalse);
      });

      test('returns false for empty string', () {
        expect(''.startsWithInvalidOperator, isFalse);
      });
    });

    group('hasConsecutiveOperators', () {
      // Same operator repeated
      final sameOperatorPatterns = [
        ('++', '5++3'),
        ('--', '5--3'),
        ('**', '5**3'),
        ('//', '5//3'),
        ('××', '5××3'),
        ('÷÷', '5÷÷3'),
      ];
      for (final (pattern, expression) in sameOperatorPatterns) {
        test('detects "$pattern" in "$expression"', () {
          expect(expression.hasConsecutiveOperators, isTrue);
        });
      }

      // Plus and minus combinations
      final plusMinusPatterns = [
        ('+-', '5+-3'),
        ('-+', '5-+3'),
      ];
      for (final (pattern, expression) in plusMinusPatterns) {
        test('detects "$pattern" in "$expression"', () {
          expect(expression.hasConsecutiveOperators, isTrue);
        });
      }

      // Multiply and divide combinations
      final mulDivPatterns = [
        ('*/', '5*/3'),
        ('/*', '5/*3'),
        ('*+', '5*+3'),
        ('/+', '5/+3'),
        ('*-', '5*-3'),
        ('/-', '5/-3'),
      ];
      for (final (pattern, expression) in mulDivPatterns) {
        test('detects "$pattern" in "$expression"', () {
          expect(expression.hasConsecutiveOperators, isTrue);
        });
      }

      // Plus with multiply/divide
      final plusMulDivPatterns = [
        ('+*', '5+*3'),
        ('+/', '5+/3'),
        ('-*', '5-*3'),
        ('-/', '5-/3'),
      ];
      for (final (pattern, expression) in plusMulDivPatterns) {
        test('detects "$pattern" in "$expression"', () {
          expect(expression.hasConsecutiveOperators, isTrue);
        });
      }

      // Power operator invalid patterns
      final powerPatterns = [
        ('^+', '2^+3'),
        ('^*', '2^*3'),
        ('^/', '2^/3'),
        ('^^', '2^^3'),
      ];
      for (final (pattern, expression) in powerPatterns) {
        test('detects "$pattern" in "$expression"', () {
          expect(expression.hasConsecutiveOperators, isTrue);
        });
      }

      // Three or more consecutive operators
      test('detects three consecutive operators', () {
        expect('5+-*3'.hasConsecutiveOperators, isTrue);
      });

      // Special case: ^- is allowed for negative exponents
      test('allows "^-" for negative exponents', () {
        expect('2^-3'.hasConsecutiveOperators, isFalse);
        expect('10^-2'.hasConsecutiveOperators, isFalse);
      });

      test('returns false for valid expressions', () {
        expect('5+3'.hasConsecutiveOperators, isFalse);
        expect('2+3*4'.hasConsecutiveOperators, isFalse);
        expect('(2+3)*4'.hasConsecutiveOperators, isFalse);
      });
    });

    group('hasEmptyParentheses', () {
      test('returns true for "()"', () {
        expect('()'.hasEmptyParentheses, isTrue);
      });

      test('returns true for expression containing "()"', () {
        expect('5+()'.hasEmptyParentheses, isTrue);
        expect('()+5'.hasEmptyParentheses, isTrue);
        expect('2+()*3'.hasEmptyParentheses, isTrue);
      });

      test('returns true for multiple empty parentheses', () {
        expect('()()+()'.hasEmptyParentheses, isTrue);
      });

      test('returns false for non-empty parentheses', () {
        expect('(5)'.hasEmptyParentheses, isFalse);
        expect('(5+3)'.hasEmptyParentheses, isFalse);
        expect('((5))'.hasEmptyParentheses, isFalse);
      });

      test('returns false for expression without parentheses', () {
        expect('5+3'.hasEmptyParentheses, isFalse);
      });
    });

    group('hasOperatorAfterOpenParen', () {
      // Invalid operators after opening parenthesis
      final invalidOperators = ['+', '*', '/', '×', '÷', '^'];
      for (final op in invalidOperators) {
        test('returns true for "($op" pattern', () {
          expect('(${op}5)'.hasOperatorAfterOpenParen, isTrue);
        });
      }

      test('returns false for "(-" (unary minus allowed)', () {
        expect('(-5)'.hasOperatorAfterOpenParen, isFalse);
        expect('2*(-3)'.hasOperatorAfterOpenParen, isFalse);
      });

      test('returns false for digit after opening parenthesis', () {
        expect('(5+3)'.hasOperatorAfterOpenParen, isFalse);
      });

      test('returns false for nested opening parenthesis', () {
        expect('((5))'.hasOperatorAfterOpenParen, isFalse);
      });
    });

    group('hasOperatorBeforeCloseParen', () {
      // All operators before closing parenthesis
      final operators = ['+', '-', '*', '/', '×', '÷', '^'];
      for (final op in operators) {
        test('returns true for "$op)" pattern', () {
          expect('(5$op)'.hasOperatorBeforeCloseParen, isTrue);
        });
      }

      test('returns false for digit before closing parenthesis', () {
        expect('(5+3)'.hasOperatorBeforeCloseParen, isFalse);
      });

      test('returns false for nested closing parenthesis', () {
        expect('((5))'.hasOperatorBeforeCloseParen, isFalse);
      });

      test('detects in nested expression', () {
        expect('((5+3)-)'.hasOperatorBeforeCloseParen, isTrue);
      });
    });
  });

  group('UnaryMinusDetectionExtension', () {
    group('isNegationSignAt', () {
      test('returns true for minus at position 0', () {
        expect('-5+3'.isNegationSignAt(0), isTrue);
        expect('-123'.isNegationSignAt(0), isTrue);
      });

      test('returns true for minus after + operator', () {
        expect('5+-3'.isNegationSignAt(2), isTrue);
      });

      test('returns true for minus after * operator', () {
        expect('5*-3'.isNegationSignAt(2), isTrue);
      });

      test('returns true for minus after / operator', () {
        expect('5/-3'.isNegationSignAt(2), isTrue);
      });

      test('returns true for minus after ^ operator', () {
        expect('2^-3'.isNegationSignAt(2), isTrue);
      });

      test('returns true for minus after × operator', () {
        expect('5×-3'.isNegationSignAt(2), isTrue);
      });

      test('returns true for minus after ÷ operator', () {
        expect('5÷-3'.isNegationSignAt(2), isTrue);
      });

      test('returns true for minus after opening parenthesis', () {
        expect('(-3)'.isNegationSignAt(1), isTrue);
        expect('2*(-3)'.isNegationSignAt(3), isTrue);
      });

      test('returns false for subtraction operator', () {
        expect('5-3'.isNegationSignAt(1), isFalse);
        expect('10-5-2'.isNegationSignAt(3), isFalse);
      });

      test('returns false for minus after digit', () {
        expect('5-3'.isNegationSignAt(1), isFalse);
      });

      test('returns false for minus after closing parenthesis', () {
        expect('(5)-3'.isNegationSignAt(3), isFalse);
      });

      test('returns false for invalid index', () {
        expect('5-3'.isNegationSignAt(-1), isFalse);
        expect('5-3'.isNegationSignAt(10), isFalse);
      });

      test('returns false if character is not minus', () {
        expect('5+3'.isNegationSignAt(1), isFalse);
        expect('5*3'.isNegationSignAt(1), isFalse);
      });

      test('returns false for empty string', () {
        expect(''.isNegationSignAt(0), isFalse);
      });
    });

    group('canHaveUnaryMinusAt', () {
      test('returns true at position 0', () {
        expect('5+3'.canHaveUnaryMinusAt(0), isTrue);
        expect(''.canHaveUnaryMinusAt(0), isTrue);
      });

      test('returns true after + operator', () {
        expect('5+'.canHaveUnaryMinusAt(2), isTrue);
      });

      test('returns true after * operator', () {
        expect('5*'.canHaveUnaryMinusAt(2), isTrue);
      });

      test('returns true after / operator', () {
        expect('5/'.canHaveUnaryMinusAt(2), isTrue);
      });

      test('returns true after ^ operator', () {
        expect('2^'.canHaveUnaryMinusAt(2), isTrue);
      });

      test('returns true after × operator', () {
        expect('5×'.canHaveUnaryMinusAt(2), isTrue);
      });

      test('returns true after ÷ operator', () {
        expect('5÷'.canHaveUnaryMinusAt(2), isTrue);
      });

      test('returns true after opening parenthesis', () {
        expect('('.canHaveUnaryMinusAt(1), isTrue);
        expect('2*('.canHaveUnaryMinusAt(3), isTrue);
      });

      test('returns false after digit', () {
        expect('5'.canHaveUnaryMinusAt(1), isFalse);
        expect('123'.canHaveUnaryMinusAt(3), isFalse);
      });

      test('returns false after closing parenthesis', () {
        expect('(5)'.canHaveUnaryMinusAt(3), isFalse);
      });

      test('returns false for index beyond string length', () {
        expect('5+3'.canHaveUnaryMinusAt(10), isFalse);
      });
    });
  });
}
