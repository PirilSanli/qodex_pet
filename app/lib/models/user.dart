enum AppRole { owner, sitter }

class AppUser {
  final String id;
  final String fullName;
  final String email;
  final AppRole role;
  final double rating;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.rating = 0,
  });
}


