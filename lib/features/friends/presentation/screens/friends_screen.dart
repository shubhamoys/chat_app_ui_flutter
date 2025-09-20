import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../domain/providers/friends_provider.dart';
import 'search_friends_screen.dart';
import 'friend_requests_screen.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../shared/models/models.dart';

class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> {
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);
  final TextEditingController _searchController = TextEditingController();
  bool _initialized = false;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    // Initialize friends once when screen is first created
    Future.microtask(() {
      if (!_initialized) {
        _initialized = true;
        ref.read(friendsProvider.notifier).initializeFriends();
      }
    });
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onRefresh() async {
    final search = _searchController.text.trim().isEmpty
        ? null
        : _searchController.text.trim();
    await ref.read(friendsProvider.notifier).loadFriends(refresh: true, search: search);
    _refreshController.refreshCompleted();
  }

  void _onLoading() async {
    await ref.read(friendsProvider.notifier).loadMoreFriends();
    _refreshController.loadComplete();
  }

  void _onSearchChanged(String query) {
    if (query.trim().isEmpty) {
      // Clear search and reload all friends
      ref.read(friendsProvider.notifier).loadFriends(refresh: true);
    } else {
      // Debounce the search to avoid too many API calls
      Future.delayed(const Duration(milliseconds: 300), () {
        if (_searchController.text.trim() == query.trim()) {
          ref.read(friendsProvider.notifier).loadFriends(
            refresh: true,
            search: query.trim(),
          );
        }
      });
    }
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        // Clear search when closing
        _searchController.clear();
        ref.read(friendsProvider.notifier).loadFriends(refresh: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final friendsState = ref.watch(friendsProvider);
    final pendingRequestsCount = friendsState.receivedRequests.where((r) => r.isPending).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends'),
        actions: [
          IconButton(
            onPressed: _toggleSearch,
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            tooltip: _isSearching ? 'Close Search' : 'Search Friends',
          ),
          IconButton(
            onPressed: () {
              context.pushSliding(const FriendRequestsScreen());
            },
            icon: Badge(
              label: Text(pendingRequestsCount.toString()),
              isLabelVisible: pendingRequestsCount > 0,
              child: const Icon(Icons.group_add),
            ),
            tooltip: 'Friend Requests',
          ),
          IconButton(
            onPressed: () {
              context.pushSliding(const SearchFriendsScreen());
            },
            icon: const Icon(Icons.person_add),
            tooltip: 'Add Friend',
          ),
        ],
      ),
      body: _buildBody(context, friendsState),
    );
  }

  Widget _buildBody(BuildContext context, FriendsState friendsState) {
    // Show loading indicator on initial load
    if (friendsState.loadingState == FriendsLoadingState.loading &&
        friendsState.friends.isEmpty) {
      return const LoadingIndicator(
        type: LoadingIndicatorType.circular,
        size: LoadingIndicatorSize.large,
        message: 'Loading friends...',
      );
    }

    // Show error state
    if (friendsState.loadingState == FriendsLoadingState.error &&
        friendsState.friends.isEmpty) {
      return _buildErrorState(context, friendsState.error);
    }

    // Show empty state (only if not searching)
    if (friendsState.isEmpty && !_isSearching) {
      return _buildEmptyState(context);
    }

    // Show friends list with optional search field
    return Column(
      children: [
        // Search field (visible when searching)
        if (_isSearching)
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
            child: AppSearchField(
              controller: _searchController,
              hintText: 'Search friends by name or username...',
              onSearchChanged: _onSearchChanged,
              autofocus: true,
            ),
          ),
        // Friends list
        Expanded(
          child: friendsState.isEmpty && _isSearching
              ? _buildNoSearchResultsState(context)
              : _buildFriendsList(context, friendsState),
        ),
      ],
    );
  }

  Widget _buildErrorState(BuildContext context, String? error) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to load friends',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(
                error,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(friendsProvider.notifier).refreshFriends();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            const SizedBox(height: 16),
            Text(
              'No friends yet',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start adding friends to see them here',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                // TODO: Navigate to friend search/add screen
              },
              icon: const Icon(Icons.person_add),
              label: const Text('Add Friends'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoSearchResultsState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            const SizedBox(height: 16),
            Text(
              'No friends found',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try searching with a different name or username',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFriendsList(BuildContext context, FriendsState friendsState) {
    return SmartRefresher(
      controller: _refreshController,
      enablePullDown: true,
      enablePullUp: friendsState.hasMore,
      onRefresh: _onRefresh,
      onLoading: _onLoading,
      header: const WaterDropHeader(),
      footer: const ClassicFooter(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: friendsState.friends.length,
        itemBuilder: (context, index) {
          final friend = friendsState.friends[index];
          return _buildFriendCard(context, friend);
        },
      ),
    );
  }

  Widget _buildFriendCard(BuildContext context, User friend) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: UserCard(
        user: friend,
        showOnlineIndicator: true,
        showLastSeen: true,
        onTap: () {
          // TODO: Navigate to chat with friend or friend profile
        },
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'chat':
                // TODO: Navigate to chat
                break;
              case 'profile':
                // TODO: Navigate to profile
                break;
              case 'remove':
                // TODO: Show remove friend confirmation
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'chat',
              child: ListTile(
                leading: Icon(Icons.chat),
                title: Text('Start Chat'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'profile',
              child: ListTile(
                leading: Icon(Icons.person),
                title: Text('View Profile'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'remove',
              child: ListTile(
                leading: Icon(Icons.person_remove, color: Colors.red),
                title:
                    Text('Remove Friend', style: TextStyle(color: Colors.red)),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
