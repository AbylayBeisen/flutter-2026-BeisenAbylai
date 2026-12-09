class AppConfig {
  static const bool useFakes = bool.fromEnvironment('USE_FAKES', defaultValue: false);
  static const String envName = String.fromEnvironment('ENV_NAME', defaultValue: 'prod');
  static const String catalogueBaseUrl = String.fromEnvironment(
    'CATALOGUE_BASE_URL',
    defaultValue: 'https://dummyjson.com',
  );
  static const String collectionBaseUrl = String.fromEnvironment(
    'COLLECTION_BASE_URL',
    defaultValue: 'https://675000000000000000000000.mockapi.io/api/v1',
  );
  static const String appVersion = '1.0.0';
}