enum UserRole {
  client('Client'),
  gerant('Gérant'),
  admin('Admin');

  final String displayName;

  const UserRole(this.displayName);

  static UserRole fromString(String value) {
    switch (value) {
      case 'Client':
        return UserRole.client;
      case 'Gérant':
        return UserRole.gerant;
      case 'Admin':
        return UserRole.admin;
      default:
        throw ArgumentError('Valeur de rôle invalide: $value');
    }
  }

  @override
  String toString() => displayName;
}
