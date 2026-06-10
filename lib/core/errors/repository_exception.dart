enum RepositoryFailureType {
  network,
  permission,
  notFound,
  validation,
  database,
  unknown,
}

class RepositoryException implements Exception {
  const RepositoryException(this.type, this.message, {this.code});

  final RepositoryFailureType type;
  final String message;
  final String? code;

  @override
  String toString() {
    final prefix = code == null ? type.name : '${type.name}($code)';
    return '$prefix: $message';
  }
}
