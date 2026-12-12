import 'package:community_repository/community_repository.dart';
import 'package:discourse_api_client/discourse_api_client.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class _Forum extends Mock implements DiscourseApiClient {}

class _Pinned extends Mock implements Topic {}

class _Cache extends Mock implements ForumFeedCache {}

void main() {
  test('uses the active feed and excludes pinned announcements', () async {
    final forum = _Forum();
    final pinned = _Pinned();
    final global = _Pinned();
    when(() => pinned.pinned).thenReturn(true);
    when(() => global.pinned).thenReturn(false);
    when(() => global.pinnedGlobally).thenReturn(true);
    when(() => forum.getHot(page: 1)).thenAnswer(
      (_) async => Top(
        users: const [],
        topicList: TopicList(
          canCreateTopic: false,
          forPeriod: null,
          perPage: 30,
          topTags: const [],
          topics: [pinned, global],
          moreTopicsUrl: '/hot?page=2',
        ),
      ),
    );
    final repository = CommunityRepository(discourseClient: forum);
    final page = await repository.getTopTopics(page: 1);
    expect(page.topics, isEmpty);
    expect(page.hasMore, isTrue);
  });

  test('only the first page updates the saved feed', () async {
    final forum = _Forum();
    final cache = _Cache();
    String? snapshot;
    when(() => cache.write(any())).thenAnswer((invocation) async {
      snapshot = invocation.positionalArguments.single as String;
    });
    when(cache.read).thenAnswer((_) async => snapshot);
    when(() => forum.getHot(page: any(named: 'page'))).thenAnswer(
      (invocation) async => Top(
        users: const [],
        topicList: TopicList(
          canCreateTopic: false,
          forPeriod: null,
          perPage: 30,
          topTags: const [],
          topics: const [],
          moreTopicsUrl:
              invocation.namedArguments[#page] == 0 ? '/hot?page=1' : null,
        ),
      ),
    );
    final repository = CommunityRepository(
      discourseClient: forum,
      cache: cache,
    );
    await repository.getTopTopics();
    await repository.getTopTopics(page: 1);
    expect((await repository.readCachedTopTopics())?.hasMore, isTrue);
    verify(() => cache.write(any())).called(1);
  });

  test('malformed and expired snapshots are ignored', () async {
    final cache = _Cache();
    final repository = CommunityRepository(
      discourseBaseUrl: 'https://example.org',
      cache: cache,
    );
    const expired =
        '{"timestamp":0,"feed":{"users":[],"topic_list":'
        '{"can_create_topic":false,"per_page":30,'
        '"top_tags":[],"topics":[]}}}';
    for (final raw in ['invalid', expired]) {
      when(cache.read).thenAnswer((_) async => raw);
      expect(await repository.readCachedTopTopics(), isNull);
    }
  });

  test('requires a forum URL when no Discourse client is injected', () {
    expect(
      CommunityRepository.new,
      throwsA(isA<ArgumentError>()),
    );
  });
}
