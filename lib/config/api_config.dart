class ApiConfig {
  static const String baseUrl = 'https://owadanexpress.com.tm/api/v1';

  // Для локальной отладки на Android-эмуляторе (пока меняете бэкенд у себя на компьютере):
  // static const String baseUrl = 'http://10.0.2.2:8000/api/v1';

  // Для запуска на реальном телефоне в той же Wi-Fi сети, что и компьютер:
  // static const String baseUrl = 'http://192.168.1.50:8000/api/v1';

  /// Web OAuth Client ID из android/app/google-services.json (client_type: 3).
  /// Сервер /auth/google/ должен принимать этот ID в поле aud Google ID token.
  static const String googleWebClientId =
      '626558989499-hh2omanjn3a8thjl6ofkrbejdopdkqll.apps.googleusercontent.com';

  /// Статистика Matomo на нашем сервере (см. инструкцию по установке).
  static const String matomoUrl = 'https://owadanexpress.com.tm/stats';

  /// ID сайта "Приложение" в Matomo (Администрирование → Сайты → Управление,
  /// колонка ID). Пока 0 — статистика просто не отправляется.
  static const int matomoAppSiteId = 2;

  /// Версия для отчётов (держите в соответствии с version в pubspec.yaml).
  static const String appVersion = '5.0';
}
