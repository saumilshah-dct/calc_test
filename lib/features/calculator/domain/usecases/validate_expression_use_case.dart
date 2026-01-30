import 'package:android_calculator_flutter/core/extensions/string_extensions.dart';
import '../entities/validation_result.dart';

/// Use case for validating mathematical expressions before evaluation.
///
/// This use case checks for common expression errors such as:
/// - Empty expressions
/// - Consecutive operators (e.g., '++', '--', '*/', '+-', '-+', '*+', '/+', etc.)
/// - Expressions starting with invalid operators
/// - Expressions ending with operators
/// - Unbalanced parentheses
/// - Invalid operator positioning
///
/// Uses string extensions from [OperatorPositionValidationExtension] and
/// [ParenthesesValidationExtension] for validation logic.
class ValidateExpressionUseCase {
  /// Executes the expression validation.
  ///
  /// Takes an [expression] string and validates it against all rules.
  /// Returns [ValidationSuccess] if valid, or [ValidationFailure] with
  /// a descriptive error message and error type if invalid.
  ValidationResult execute(String expression) {
    // Trim whitespace for validation
    final trimmed = expression.trim();

    // Check for empty expression
    if (trimmed.isEmpty) {
      return const ValidationFailure(
        'Expression cannot be empty',
        type: ValidationErrorType.emptyExpression,
      );
    }

    // Check for expression starting with invalid operators
    if (trimmed.startsWithInvalidOperator) {
      return const ValidationFailure(
        'Expression cannot start with an operator',
        type: ValidationErrorType.startsWithOperator,
      );
    }

    // Check for expression ending with an operator
    if (trimmed.endsWithOperator) {
      return const ValidationFailure(
        'Expression cannot end with an operator',
        type: ValidationErrorType.endsWithOperator,
      );
    }

    // Check for consecutive operators
    if (trimmed.hasConsecutiveOperators) {
      return const ValidationFailure(
        'Invalid consecutive operators',
        type: ValidationErrorType.consecutiveOperators,
      );
    }

    // Check for unbalanced parentheses
    final parenthesesError = trimmed.parenthesesValidationError;
    if (parenthesesError != null) {
      return ValidationFailure(
        parenthesesError,
        type: ValidationErrorType.unmatchedParenthesis,
      );
    }

    // Check for empty parentheses
    if (trimmed.hasEmptyParentheses) {
      return const ValidationFailure(
        'Empty parentheses are not allowed',
        type: ValidationErrorType.emptyParentheses,
      );
    }

    // Check for operator after opening parenthesis (except unary minus)
    if (trimmed.hasOperatorAfterOpenParen) {
      return const ValidationFailure(
        'Invalid operator after opening parenthesis',
        type: ValidationErrorType.operatorAfterOpenParen,
      );
    }

    // Check for operator before closing parenthesis
    if (trimmed.hasOperatorBeforeCloseParen) {
      return const ValidationFailure(
        'Invalid operator before closing parenthesis',
        type: ValidationErrorType.operatorBeforeCloseParen,
      );
    }

    // All validations passed
    return const ValidationSuccess();
  }
}
