import 'auth_failure.dart';

class AuthResult<T> {
  const AuthResult._({this.data, this.failure});

  const AuthResult.success(T data) : this._(data: data);

  const AuthResult.failure(AuthFailure failure) : this._(failure: failure);

  final T? data;
  final AuthFailure? failure;

  bool get isSuccess => failure == null;

  R when<R>({
    required R Function(T data) success,
    required R Function(AuthFailure failure) failure,
  }) {
    final currentFailure = this.failure;
    if (currentFailure != null) return failure(currentFailure);
    return success(data as T);
  }
}
