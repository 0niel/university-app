import 'package:community_repository/community_repository.dart';
import 'package:storage/storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ForumFeedStore implements ForumFeedCache {
  const ForumFeedStore({
    required this.forum,
    required this._storage,
    required this._client,
  });

  final String forum;
  final Storage _storage;
  final SupabaseClient _client;

  String get _key => 'discourse.hot.$forum';

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String value) => _storage.write(key: _key, value: value);

  Future<Map<String, dynamic>> Function()? get hotFallback =>
      forum == 'https://mirea.ninja' || forum == 'https://mirea.ninja/'
      ? _loadForumHot
      : null;

  Future<Map<String, dynamic>> _loadForumHot() async {
    final response = await _client.functions.invoke(
      'forum-hot',
      method: HttpMethod.get,
    );
    final Object? data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Invalid forum response');
    }
    return data;
  }
}
