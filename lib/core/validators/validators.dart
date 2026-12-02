/// Regras de validação reutilizadas pelos formulários e pelos use cases.
/// Cada função devolve a mensagem de erro, ou `null` quando o valor é válido.
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static const int minPasswordLength = 6;

  static String? required(String? value, {String field = 'Campo'}) {
    if (value == null || value.trim().isEmpty) return '$field é obrigatório';
    return null;
  }

  static String? email(String? value) {
    final requiredError = required(value, field: 'E-mail');
    if (requiredError != null) return requiredError;
    if (!_emailRegex.hasMatch(value!.trim())) return 'E-mail inválido';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Senha é obrigatória';
    if (value.length < minPasswordLength) {
      return 'A senha deve ter ao menos $minPasswordLength caracteres';
    }
    return null;
  }
}
