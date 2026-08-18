/// Payloads copied from real DummyJSON responses so the parsing tests are
/// exercised against the shape the backend actually returns.
abstract final class Fixtures {
  static Map<String, dynamic> loginResponse({
    String accessToken = 'access-token-123',
    String? refreshToken = 'refresh-token-456',
  }) =>
      <String, dynamic>{
        'id': 1,
        'username': 'emilys',
        'email': 'emily.johnson@x.dummyjson.com',
        'firstName': 'Emily',
        'lastName': 'Johnson',
        'gender': 'female',
        'image': 'https://dummyjson.com/icon/emilys/128',
        'accessToken': accessToken,
        'refreshToken': refreshToken,
      };

  static Map<String, dynamic> post({int id = 1}) => <String, dynamic>{
        'id': id,
        'title': 'His mother had always taught him',
        'body': 'His mother had always taught him not to ever think of himself.',
        'tags': <String>['history', 'american', 'crime'],
        'reactions': <String, dynamic>{'likes': 192, 'dislikes': 25},
        'views': 305,
        'userId': 121,
      };

  static Map<String, dynamic> postsPage({
    int count = 2,
    int total = 251,
    int skip = 0,
    int limit = 10,
    int startId = 1,
  }) =>
      <String, dynamic>{
        'posts': List<Map<String, dynamic>>.generate(
          count,
          (index) => post(id: startId + index),
        ),
        'total': total,
        'skip': skip,
        'limit': limit,
      };

  static Map<String, dynamic> emptyPostsPage() => <String, dynamic>{
        'posts': <Map<String, dynamic>>[],
        'total': 0,
        'skip': 0,
        'limit': 10,
      };
}
