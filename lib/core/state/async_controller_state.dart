import '../errors/repository_exception.dart';

class AsyncControllerState<T> {
  const AsyncControllerState({this.isLoading = false, this.data, this.error});

  final bool isLoading;
  final T? data;
  final RepositoryException? error;

  AsyncControllerState<T> copyWith({
    bool? isLoading,
    T? data,
    bool clearData = false,
    RepositoryException? error,
    bool clearError = false,
  }) {
    return AsyncControllerState<T>(
      isLoading: isLoading ?? this.isLoading,
      data: clearData ? null : data ?? this.data,
      error: clearError ? null : error ?? this.error,
    );
  }
}

RepositoryException repositoryExceptionFromObject(Object error) {
  if (error is RepositoryException) return error;

  return const RepositoryException(
    RepositoryFailureType.unknown,
    'İşlem tamamlanamadı. Lütfen tekrar deneyin.',
  );
}
