/// Usuário autenticado, como o domínio o enxerga (sem dados sensíveis).
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
  });

  final String id;
  final String name;
  final String email;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;
}
