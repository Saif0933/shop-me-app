class Config {
  static const brand = 'Aurelle', prefix = '+91', locale = 'en_IN';
  static const environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'demo',
  );
  static const demo = environment == 'demo';
  static const gift = true;
}
