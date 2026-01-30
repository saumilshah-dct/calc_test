/// Extensions on [String] for calculator expression parsing and validation.
///
/// This file provides reusable string manipulation utilities commonly used
/// across calculator use cases, including character classification, expression
/// normalization, parentheses validation, operator position validation, and
/// unary minus detection.
///
/// These extensions consolidate duplicated logic from:
/// - [Expression] entity
/// - [ValidateExpressionUseCase]
/// - [EvaluateExpressionUseCase]
/// - [NegateValueUseCase]

/// Extension on [String] for single-character classification.
///
/// Provides convenient methods to check character types commonly used
/// in calculator expression parsing.
extension StringCharacterExtension on String {
  /// List of valid display operator characters.
  ///
  /// Includes both ASCII and Unicode variants:
  /// `+`, `-`, `*`, `/`, `×`, `÷`, `^`
  static const List<String> displayOperators = [
    '+',
    '-',
    '*',
    '/',
    '×',
    '÷',
    '^'
  ];

  /// List of valid calculation operator characters (ASCII only).
  ///
  /// Used during expression evaluation after normalization:
  /// `+`, `-`, `*`, `/`, `^`
  static const List<String> calculationOperators = ['+', '-', '*', '/', '^'];

  /// List of characters that allow unary minus after them.
  ///
  /// A minus sign following any of these characters is considered
  /// a negation (unary minus) rather than subtraction.
  static const List<String> unaryMinusPreceders = [
    '+',
    '*',
    '/',
    '^',
    '×',
    '÷',
    '('
  ];

  /// Returns `true` if this single character is a valid display operator.
  ///
  /// Display operators include both ASCII and Unicode variants:
  /// `+`, `-`, `*`, `/`, `×`, `÷`, `^`
  ///
  /// Example:
  /// ```dart
  /// '+'.isOperator // true
  /// '×'.isOperator // true
  /// '5'.isOperator // false
  /// ```
  bool get isOperator => displayOperators.contains(this);

  /// Returns `true` if this single character is a calculation operator.
  ///
  /// Calculation operators are ASCII-only variants used during evaluation:
  /// `+`, `-`, `*`, `/`, `^`
  ///
  /// Example:
  /// ```dart
  /// '*'.isCalculationOperator // true
  /// '×'.isCalculationOperator // false (use normalizedForCalculation first)
  /// ```
  bool get isCalculationOperator => calculationOperators.contains(this);

  /// Returns `true` if this single character is a digit (0-9).
  ///
  /// Uses code unit comparison for efficiency.
  ///
  /// Example:
  /// ```dart
  /// '5'.isDigit // true
  /// 'a'.isDigit // false
  /// ```
  bool get isDigit =>
      length == 1 && codeUnitAt(0) >= 48 && codeUnitAt(0) <= 57;

  /// Returns `true` if this single character is part of a number.
  ///
  /// Number characters include digits (0-9) and decimal point (.).
  ///
  /// Example:
  /// ```dart
  /// '5'.isNumberChar // true
  /// '.'.isNumberChar // true
  /// '+'.isNumberChar // false
  /// ```
  bool get isNumberChar => isDigit || this == '.';

  /// Returns `true` if this single character is a digit or decimal point.
  ///
  /// Alias for [isNumberChar] for semantic clarity in tokenization.
  bool get isDigitOrDecimal => isNumberChar;
}

/// Extension on [String] for expression normalization.
///
/// Provides methods to normalize calculator expressions for evaluation,
/// converting display characters to their calculation equivalents.
extension ExpressionNormalizationExtension on String {
  /// Returns the expression with display operators converted to calculation operators.
  ///
  /// Conversions:
  /// - `×` → `*`
  /// - `÷` → `/`
  ///
  /// Example:
  /// ```dart
  /// '5×3÷2'.normalizedForCalculation // '5*3/2'
  /// ```
  String get normalizedForCalculation =>
      replaceAll('×', '*').replaceAll('÷', '/');

  /// Returns the expression with all whitespace removed.
  ///
  /// Useful for validation and parsing where whitespace is insignificant.
  ///
  /// Example:
  /// ```dart
  /// '5 + 3'.withoutWhitespace // '5+3'
  /// ```
  String get withoutWhitespace => replaceAll(' ', '');
}

/// Extension on [String] for parentheses validation.
///
/// Provides methods to validate parentheses balance in expressions,
/// used by both validation and evaluation use cases.
extension ParenthesesValidationExtension on String {
  /// Returns `true` if parentheses in this string are balanced.
  ///
  /// Balanced means:
  /// - Equal number of opening and closing parentheses
  /// - No closing parenthesis appears before its matching opening parenthesis
  ///
  /// Example:
  /// ```dart
  /// '(2+3)'.hasBalancedParentheses  // true
  /// '((2+3)'.hasBalancedParentheses // false
  /// ')2+3('.hasBalancedParentheses  // false
  /// ```
  bool get hasBalancedParentheses {
    int count = 0;
    for (int i = 0; i < length; i++) {
      final char = this[i];
      if (char == '(') {
        count++;
      } else if (char == ')') {
        count--;
        if (count < 0) return false;
      }
    }
    return count == 0;
  }

  /// Returns the parentheses balance as an integer.
  ///
  /// - Positive: more opening parentheses than closing
  /// - Negative: more closing parentheses than opening
  /// - Zero: balanced (but may still be invalid if closing comes before opening)
  ///
  /// Example:
  /// ```dart
  /// '((2+3)'.parenthesesBalance  // 1
  /// '(2+3))'.parenthesesBalance  // -1
  /// '(2+3)'.parenthesesBalance   // 0
  /// ```
  int get parenthesesBalance {
    int count = 0;
    for (int i = 0; i < length; i++) {
      if (this[i] == '(') {
        count++;
      } else if (this[i] == ')') {
        count--;
      }
    }
    return count;
  }

  /// Validates parentheses and returns an error message if invalid.
  ///
  /// Returns `null` if parentheses are valid.
  /// Returns descriptive error message if invalid.
  ///
  /// Example:
  /// ```dart
  /// '(2+3)'.parenthesesValidationError  // null
  /// '(2+3'.parenthesesValidationError   // 'Unmatched opening parenthesis'
  /// '2+3)'.parenthesesValidationError   // 'Unmatched closing parenthesis'
  /// ```
  String? get parenthesesValidationError {
    int openCount = 0;
    for (int i = 0; i < length; i++) {
      final char = this[i];
      if (char == '(') {
        openCount++;
      } else if (char == ')') {
        openCount--;
        if (openCount < 0) {
          return 'Unmatched closing parenthesis';
        }
      }
    }
    if (openCount > 0) {
      return 'Unmatched opening parenthesis';
    }
    return null;
  }
}

/// Extension on [String] for operator position validation.
///
/// Provides methods to detect invalid operator placements in expressions,
/// used primarily by ValidateExpressionUseCase.
extension OperatorPositionValidationExtension on String {
  /// Regex pattern for detecting invalid consecutive operator combinations.
  ///
  /// Matches patterns like: ++, --, +-, -+, */, /*, etc.
  /// Note: `^-` is allowed for negative exponents (e.g., `2^-3`).
  static final RegExp _consecutiveOperatorsPattern = RegExp(
      r'(\+\+|--|'
      r'\+\-|\-\+|'
      r'\*\/|\/\*|'
      r'\*\+|\/\+|'
      r'\+\*|\+\/|'
      r'\-\*|\-\/|'
      r'\*\-|\/\-|'
      r'\*\*|\/\/|'
      r'×\/|\/×|'
      r'×\+|÷\+|'
      r'\+×|\+÷|'
      r'\-×|\-÷|'
      r'×\-|÷\-|'
      r'××|÷÷|'
      r'×÷|÷×|'
      r'\^[+*/×÷^]|'
      r'[+\-*/×÷]\^(?!\-)|'
      r'[+\-*/×÷^]{3,})');

  /// Returns `true` if expression ends with an operator.
  ///
  /// Example:
  /// ```dart
  /// '5+'.endsWithOperator  // true
  /// '5+3'.endsWithOperator // false
  /// ```
  bool get endsWithOperator => RegExp(r'[+\-*/×÷^]$').hasMatch(this);

  /// Returns `true` if expression starts with an invalid operator.
  ///
  /// Unary minus (`-`) at the start is allowed.
  ///
  /// Example:
  /// ```dart
  /// '+5'.startsWithInvalidOperator // true
  /// '-5'.startsWithInvalidOperator // false (unary minus allowed)
  /// '5+3'.startsWithInvalidOperator // false
  /// ```
  bool get startsWithInvalidOperator => RegExp(r'^[+*/×÷^]').hasMatch(this);

  /// Returns `true` if expression has consecutive invalid operators.
  ///
  /// Note: `^-` is allowed for negative exponents (e.g., `2^-3`).
  ///
  /// Example:
  /// ```dart
  /// '5++3'.hasConsecutiveOperators // true
  /// '2^-3'.hasConsecutiveOperators // false (negative exponent allowed)
  /// ```
  bool get hasConsecutiveOperators =>
      _consecutiveOperatorsPattern.hasMatch(this);

  /// Returns `true` if expression contains empty parentheses `()`.
  ///
  /// Example:
  /// ```dart
  /// '()'.hasEmptyParentheses   // true
  /// '5+()'.hasEmptyParentheses // true
  /// '(5)'.hasEmptyParentheses  // false
  /// ```
  bool get hasEmptyParentheses => contains('()');

  /// Returns `true` if there's an operator after opening parenthesis.
  ///
  /// Unary minus is allowed (e.g., `(-5)` is valid).
  ///
  /// Example:
  /// ```dart
  /// '(+5)'.hasOperatorAfterOpenParen // true
  /// '(-5)'.hasOperatorAfterOpenParen // false (unary minus allowed)
  /// ```
  bool get hasOperatorAfterOpenParen => RegExp(r'\([+*/×÷^]').hasMatch(this);

  /// Returns `true` if there's an operator before closing parenthesis.
  ///
  /// Example:
  /// ```dart
  /// '(5+)'.hasOperatorBeforeCloseParen // true
  /// '(5)'.hasOperatorBeforeCloseParen  // false
  /// ```
  bool get hasOperatorBeforeCloseParen =>
      RegExp(r'[+\-*/×÷^]\)').hasMatch(this);
}

/// Extension on [String] for unary minus detection.
///
/// Provides methods to determine if a minus sign is a negation operator
/// (unary minus) or a subtraction operator (binary minus).
extension UnaryMinusDetectionExtension on String {
  /// Returns `true` if the character at [index] is a unary minus (negation).
  ///
  /// A minus is considered unary if:
  /// - It's at position 0 (start of expression)
  /// - It's preceded by an operator (`+`, `*`, `/`, `^`, `×`, `÷`)
  /// - It's preceded by an opening parenthesis `(`
  ///
  /// Example:
  /// ```dart
  /// '-5+3'.isNegationSignAt(0)   // true (start of expression)
  /// '5+-3'.isNegationSignAt(2)   // true (after +)
  /// '(-3)'.isNegationSignAt(1)   // true (after opening paren)
  /// '5-3'.isNegationSignAt(1)    // false (subtraction)
  /// ```
  bool isNegationSignAt(int index) {
    if (index < 0 || index >= length) return false;
    if (this[index] != '-') return false;
    if (index == 0) return true;

    final charBefore = this[index - 1];
    return StringCharacterExtension.unaryMinusPreceders.contains(charBefore);
  }

  /// Returns `true` if a unary minus can be inserted at [index].
  ///
  /// Unary minus can be inserted:
  /// - At position 0 (start of expression)
  /// - After an operator or opening parenthesis
  ///
  /// Example:
  /// ```dart
  /// '5+3'.canHaveUnaryMinusAt(0) // true (start)
  /// '5+'.canHaveUnaryMinusAt(2)  // true (after +)
  /// '('.canHaveUnaryMinusAt(1)   // true (after opening paren)
  /// '5'.canHaveUnaryMinusAt(1)   // false (after digit)
  /// ```
  bool canHaveUnaryMinusAt(int index) {
    if (index == 0) return true;
    if (index > length) return false;

    final charBefore = this[index - 1];
    return StringCharacterExtension.unaryMinusPreceders.contains(charBefore);
  }
}
