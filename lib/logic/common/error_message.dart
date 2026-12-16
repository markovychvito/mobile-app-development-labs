import 'package:my_project/domain/exceptions/app_exception.dart';

/// Текст помилки для користувача. Очікувані помилки ([AppException])
/// мають власне повідомлення, решта — загальне.
String errorMessage(Object error) => switch (error) {
  AppException(:final message) => message,
  _ => 'Щось пішло не так. Спробуйте ще раз',
};
