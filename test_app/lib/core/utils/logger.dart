import 'dart:developer' as developer;

class Logger {
  static void log(String message, {String? name}) {
    developer.log(message, name: name ?? 'VaccinRappel');
  }

  static void error(String message, {String? name, Object? error}) {
    developer.log(
      message,
      name: name ?? 'VaccinRappel',
      error: error,
    );
  }
}