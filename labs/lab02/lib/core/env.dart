abstract final class Env {
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const catalogueHost = 'openlibrary.org';
  static const catalogueContact = String.fromEnvironment(
    'OPEN_LIBRARY_CONTACT',
  );
  static const shelfUrl = String.fromEnvironment('SHELF_URL');
}
