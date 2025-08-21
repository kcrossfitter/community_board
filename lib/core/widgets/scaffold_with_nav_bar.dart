import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/post/domain/entities/post_display.dart';
import '../../features/post/presentation/viewmodels/post_list_viewmodel.dart';
import '../errors/failures.dart';
import '../providers/realtime_service_provider.dart';
import '../providers/supabase_providers.dart';

class ScaffoldWithNavBar extends ConsumerWidget {
  const ScaffoldWithNavBar({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<PostDisplay>>(newPostStreamProvider, (
      previous,
      next,
    ) {
      if (!context.mounted) return;

      next.whenOrNull(
        data: (newPost) {
          final currentUserId = ref
              .read(supabaseClientProvider)
              .auth
              .currentUser
              ?.id;

          if (newPost.authorId != currentUserId) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('A new post has been uploaded!'),
                action: SnackBarAction(
                  label: 'View',
                  onPressed: () {
                    // Bloc version과 유사한 형태로 고쳐야 함
                    ref
                        .read(postListViewModelProvider.notifier)
                        .prependPost(newPost);
                  },
                ),
              ),
            );
          }
        },
        error: (error, stackTrace) {
          // print('Stream error: $error');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to receive Realtime updates: ${error is Failure ? error.message : error.toString()}',
              ),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        },
      );
    });

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Post',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_outlined),
            activeIcon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outlined),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: navigationShell.currentIndex,
        onTap: (int index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
