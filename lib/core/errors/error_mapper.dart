import 'app_exception.dart';

AppException mapError(Object error) {
  if (error is AppException) return error;
  return AppException(error.toString());
}
