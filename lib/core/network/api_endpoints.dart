
abstract final class ApiEndpoints {
  static const String login = '/auth/login';
  static const String currentUser = '/auth/me';
  static const String posts = '/posts';
  static const String searchPosts = '/posts/search';

  static String postById(int id) => '/posts/$id';
}
