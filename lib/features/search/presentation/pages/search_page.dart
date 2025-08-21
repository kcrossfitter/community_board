import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/router/route_constants.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../../post/presentation/widgets/post_card.dart';
import '../states/search_state_model.dart';
import '../viewmodels/search_viewmodel.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        ref
            .read(searchViewmodelProvider.notifier)
            .onTabChanged(_tabController.index);
      }
    });

    _searchController.addListener(() {
      ref
          .read(searchViewmodelProvider.notifier)
          .onQueryChanged(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<SearchStateModel>(searchViewmodelProvider, (previous, next) {
      if (previous?.status != SearchStateModelStatus.failure &&
          next.status == SearchStateModelStatus.failure) {
        if (next.failure != null) {
          showErrorSnackbar(context, message: next.failure!.message);
        }
      }
    });

    final state = ref.watch(searchViewmodelProvider);
    final isLoading = state.isUserLoading || state.isPostLoading;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search posts...',
            border: InputBorder.none,
            suffixIcon: state.query.isNotEmpty
                ? IconButton(
                    onPressed: _searchController.clear,
                    icon: const Icon(Icons.clear, size: 20),
                  )
                : null,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kTextTabBarHeight + 3),
          child: Column(
            children: [
              TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Users'),
                  Tab(text: 'Posts'),
                ],
              ),
              SizedBox(
                height: 3,
                child: isLoading ? const LinearProgressIndicator() : null,
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildUserResultsTab(context, state),
          _buildPostResultsTab(context, state),
        ],
      ),
    );
  }

  Widget _buildUserResultsTab(BuildContext context, SearchStateModel state) {
    // status가 loadInProgress이고 users가 비어있으면 전체 로딩 인디케이터
    if (state.status == SearchStateModelStatus.loadInProgress &&
        state.users.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.query.trim().isEmpty) {
      return const Center(child: Text('Search for users by their username'));
    }

    if (state.users.isEmpty && state.status == SearchStateModelStatus.success) {
      return Center(child: Text('No users found for "${state.query}"'));
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: state.users.length,
      itemBuilder: (context, index) {
        final user = state.users[index];

        return ListTile(
          leading: CircleAvatar(
            backgroundImage:
                (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
                ? CachedNetworkImageProvider(user.avatarUrl!)
                : null,
            child: (user.avatarUrl == null || user.avatarUrl!.isEmpty)
                ? const Icon(Icons.person)
                : null,
          ),
          title: Text(user.username),
          onTap: () {
            context.pushNamed(
              RouteNames.userDetail,
              pathParameters: {'userId': user.id},
            );
          },
        );
      },
    );
  }

  Widget _buildPostResultsTab(BuildContext context, SearchStateModel state) {
    final query = state.query.trim();

    if (state.status == SearchStateModelStatus.loadInProgress &&
        state.posts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (query.isEmpty || query.length < 2) {
      return const Center(
        child: Text('Enter at least 2 characters to search for posts'),
      );
    }

    if (state.posts.isEmpty && state.status == SearchStateModelStatus.success) {
      return Center(child: Text('No posts found for "${state.query}"'));
    }

    return ListView.builder(
      itemCount: state.posts.length,
      itemBuilder: (context, index) => PostCard(post: state.posts[index]),
    );
  }
}
// class SearchPage extends ConsumerStatefulWidget {
//   const SearchPage({super.key});

//   @override
//   ConsumerState<SearchPage> createState() => _SearchPageState();
// }

// class _SearchPageState extends ConsumerState<SearchPage> {
//   final _searchController = TextEditingController();

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   void _onSearchSubmitted(String query) {
//     if (query.trim().isNotEmpty) {
//       ref.read(searchViewModelProvider.notifier).search(query);
//     }
//   }

//   void _clearSearch() {
//     _searchController.clear();
//     ref.read(searchViewModelProvider.notifier).clear();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final searchState = ref.watch(searchViewModelProvider);

//     return Scaffold(
//       appBar: AppBar(
//         title: TextField(
//           controller: _searchController,
//           autofocus: true,
//           decoration: const InputDecoration(
//             hintText: 'Search posts...',
//             border: InputBorder.none,
//           ),
//           onSubmitted: _onSearchSubmitted,
//         ),
//         actions: [
//           IconButton(onPressed: _clearSearch, icon: const Icon(Icons.clear)),
//         ],
//       ),
//       body: searchState.when(
//         loading: () => const Center(child: CircularProgressIndicator()),
//         error: (error, stackTrace) => Center(child: Text('Error: $error')),
//         data: (posts) {
//           // 아직 검색어를 입력하지 않은 초기 상태
//           if (_searchController.text.trim().isEmpty) {
//             return const Center(
//               child: Text('Enter a query to search for posts.'),
//             );
//           }
//           // 검색 결과가 없을 때
//           if (posts.isEmpty) {
//             return const Center(child: Text('No results found'));
//           }
//           // 검색 결과가 있을 때
//           return ListView.builder(
//             itemCount: posts.length,
//             itemBuilder: (context, index) {
//               return PostCard(
//                 post: posts[index],
//                 detailRouteName: RouteNames.searchPostDetail,
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }
