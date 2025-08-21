import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/supabase_providers.dart';
import '../../data/datasources/search_remote_data_source.dart';
import '../../data/datasources/supabase_search_remote_data_source.dart';
import '../../data/repositories/search_repository_impl.dart';
import '../../domain/repositories/search_repository.dart';
import '../../domain/usecases/search_posts_usecase.dart';
import '../../domain/usecases/search_users_usecase.dart';

part 'search_dependency_providers.g.dart';

@riverpod
SearchRemoteDataSource searchRemoteDataSource(Ref ref) {
  return SupabaseSearchRemoteDataSource(
    supabaseClient: ref.watch(supabaseClientProvider),
  );
}

@riverpod
SearchRepository searchRepository(Ref ref) {
  return SearchRepositoryImpl(
    searchRemoteDataSource: ref.watch(searchRemoteDataSourceProvider),
  );
}

@riverpod
SearchPostsUseCase searchPostsUseCase(Ref ref) {
  return SearchPostsUseCase(
    searchRepository: ref.watch(searchRepositoryProvider),
  );
}

@riverpod
SearchUsersUseCase searchUsersUseCase(Ref ref) {
  return SearchUsersUseCase(
    searchRepository: ref.watch(searchRepositoryProvider),
  );
}
