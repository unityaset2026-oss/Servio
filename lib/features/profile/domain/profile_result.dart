import 'profile_failure.dart';

class ProfileResult<T> {
  const ProfileResult._({this.data, this.failure});

  const ProfileResult.success(T data) : this._(data: data);

  const ProfileResult.failure(ProfileFailure failure)
      : this._(failure: failure);

  final T? data;
  final ProfileFailure? failure;

  bool get isSuccess => failure == null;

  R when<R>({
    required R Function(T data) success,
    required R Function(ProfileFailure failure) failure,
  }) {
    final currentFailure = this.failure;
    if (currentFailure != null) return failure(currentFailure);
    return success(data as T);
  }
}
