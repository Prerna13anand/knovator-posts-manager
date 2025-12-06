import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';

import 'package:knovator_flutter_task/logic/post_list/post_list_bloc.dart';
import 'package:knovator_flutter_task/logic/post_list/post_list_event.dart';
import 'package:knovator_flutter_task/logic/post_list/post_list_state.dart';
import 'package:knovator_flutter_task/data/repositories/posts_repository.dart';
import 'package:knovator_flutter_task/data/models/post_model.dart';
import 'package:knovator_flutter_task/core/error/failure.dart';

// Mock classes
class MockPostsRepository extends Mock implements PostsRepository {}

void main() {
  late PostListBloc bloc;
  late MockPostsRepository mockRepository;

  // Test data
  final tPosts = [
    const PostModel(
      id: 1,
      userId: 1,
      title: 'Test Post 1',
      body: 'Test Body 1',
      isRead: false,
    ),
    const PostModel(
      id: 2,
      userId: 1,
      title: 'Test Post 2',
      body: 'Test Body 2',
      isRead: true,
    ),
  ];

  setUp(() {
    mockRepository = MockPostsRepository();
    bloc = PostListBloc(repository: mockRepository);
  });

  tearDown(() {
    bloc.close();
  });

  group('PostListBloc', () {
    test('initial state is PostListInitial', () {
      expect(bloc.state, PostListInitial());
    });

    group('LoadPostsFromCache', () {
      blocTest<PostListBloc, PostListState>(
        'emits [PostListLoading, PostListLoaded] when cache has posts',
        build: () {
          when(() => mockRepository.getCachedPosts())
              .thenAnswer((_) async => Right(tPosts));
          return bloc;
        },
        act: (bloc) => bloc.add(LoadPostsFromCache()),
        expect: () => [
          PostListLoading(),
          PostListLoaded(posts: tPosts),
        ],
      );

      blocTest<PostListBloc, PostListState>(
        'fetches from API when cache is empty',
        build: () {
          when(() => mockRepository.getCachedPosts())
              .thenAnswer((_) async => const Right([]));
          when(() => mockRepository.getPosts())
              .thenAnswer((_) async => Right(tPosts));
          return bloc;
        },
        act: (bloc) => bloc.add(LoadPostsFromCache()),
        wait: const Duration(milliseconds: 100),
        expect: () => [
          PostListLoading(),
          PostListLoaded(posts: tPosts, isRefreshing: false),
        ],
      );
    });

    group('FetchPostsFromApi', () {
      blocTest<PostListBloc, PostListState>(
        'emits [PostListLoading, PostListLoaded] when fetch succeeds',
        build: () {
          when(() => mockRepository.getPosts())
              .thenAnswer((_) async => Right(tPosts));
          return bloc;
        },
        act: (bloc) => bloc.add(FetchPostsFromApi()),
        expect: () => [
          PostListLoading(),
          PostListLoaded(posts: tPosts, isRefreshing: false),
        ],
      );

      blocTest<PostListBloc, PostListState>(
        'emits [PostListLoading, PostListError] when fetch fails',
        build: () {
          when(() => mockRepository.getPosts())
              .thenAnswer((_) async => const Left(
                    NetworkFailure('No internet connection'),
                  ),);
          return bloc;
        },
        act: (bloc) => bloc.add(FetchPostsFromApi()),
        expect: () => [
          PostListLoading(),
          const PostListError(message: 'No internet connection'),
        ],
      );
    });

    group('MarkPostAsRead', () {
      blocTest<PostListBloc, PostListState>(
        'updates post read status successfully',
        build: () {
          when(() => mockRepository.markPostAsRead(1))
              .thenAnswer((_) async => const Right(null));
          when(() => mockRepository.getCachedPosts())
              .thenAnswer((_) async => Right(tPosts));
          return bloc;
        },
        act: (bloc) => bloc.add(const MarkPostAsRead(1)),
        expect: () => [
          PostListLoaded(posts: tPosts),
        ],
      );
    });

    group('RefreshPosts', () {
      blocTest<PostListBloc, PostListState>(
        'refreshes posts from API',
        build: () {
          when(() => mockRepository.getPosts())
              .thenAnswer((_) async => Right(tPosts));
          return bloc;
        },
        act: (bloc) => bloc.add(RefreshPosts()),
        expect: () => [
          PostListLoaded(posts: tPosts, isRefreshing: false),
        ],
      );
    });
  });
}
