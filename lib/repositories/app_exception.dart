/// Eksepsi domain berbahasa Indonesia untuk galat jaringan, RLS, dan autentikasi.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}
