import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/providers/friends_provider.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../shared/models/models.dart';

class SearchFriendsScreen extends ConsumerStatefulWidget {
  const SearchFriendsScreen({super.key});

  @override
  ConsumerState<SearchFriendsScreen> createState() => _SearchFriendsScreenState();
}

class _SearchFriendsScreenState extends ConsumerState<SearchFriendsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (query.trim().isEmpty) {
      ref.read(friendsProvider.notifier).clearSearchResults();
    } else {
      // Debounce the search to avoid too many API calls
      Future.delayed(const Duration(milliseconds: 300), () {
        if (_searchController.text.trim() == query.trim()) {
          ref.read(friendsProvider.notifier).searchUsers(query);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final friendsState = ref.watch(friendsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Friends'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search field
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: AppSearchField(
              controller: _searchController,
              hintText: 'Search by name or username...',
              onSearchChanged: _onSearchChanged,
              autofocus: true,
            ),
          ),
          // Search results
          Expanded(
            child: _buildSearchResults(context, friendsState),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(BuildContext context, FriendsState friendsState) {
    // Show loading indicator while searching
    if (friendsState.loadingState == FriendsLoadingState.searching) {
      return const LoadingIndicator(
        type: LoadingIndicatorType.circular,
        size: LoadingIndicatorSize.large,
        message: 'Searching users...',
      );
    }

    // Show error state
    if (friendsState.loadingState == FriendsLoadingState.error &&
        friendsState.error != null &&
        _searchController.text.trim().isNotEmpty) {
      return _buildErrorState(context, friendsState.error!);
    }

    // Show empty search state
    if (_searchController.text.trim().isEmpty) {
      return _buildEmptySearchState(context);
    }

    // Show no results found
    if (friendsState.searchResults.isEmpty) {
      return _buildNoResultsState(context);
    }

    // Show search results
    return _buildResultsList(context, friendsState.searchResults);
  }

  Widget _buildEmptySearchState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 64,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            const SizedBox(height: 16),
            Text(
              'Search for friends',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start typing to find users by name or username',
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

  Widget _buildNoResultsState(BuildContext context) {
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
              'No users found',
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

  Widget _buildErrorState(BuildContext context, String error) {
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
              'Search failed',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                if (_searchController.text.trim().isNotEmpty) {
                  ref.read(friendsProvider.notifier).searchUsers(_searchController.text);
                }
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsList(BuildContext context, List<User> users) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return _buildUserCard(context, user);
      },
    );
  }

  Widget _buildUserCard(BuildContext context, User user) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: UserCard(
        user: user,
        showOnlineIndicator: true,
        showLastSeen: true,
        onTap: () {
          // TODO: Show user profile or send friend request directly
        },
        trailing: _buildActionButton(context, user),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, User user) {
    final friendsState = ref.watch(friendsProvider);

    // Check if user is already a friend
    final isAlreadyFriend = friendsState.friends.any((friend) => friend.id == user.id);

    if (isAlreadyFriend) {
      return const Chip(
        label: Text('Friend'),
        backgroundColor: Colors.green,
        labelStyle: TextStyle(color: Colors.white),
      );
    }

    // Check if friend request already sent
    final hasRequestSent = friendsState.sentRequests.any((request) =>
        request.toUserId == user.id && request.isPending);

    if (hasRequestSent) {
      return const Chip(
        label: Text('Request Sent'),
        backgroundColor: Colors.orange,
        labelStyle: TextStyle(color: Colors.white),
      );
    }

    // Show send friend request button
    return ElevatedButton.icon(
      onPressed: () {
        // TODO: Implement send friend request
        _sendFriendRequest(user);
      },
      icon: const Icon(Icons.person_add, size: 16),
      label: const Text('Add'),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(80, 32),
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
    );
  }

  void _sendFriendRequest(User user) {
    // TODO: Implement send friend request functionality
    // This will be implemented when we have the send friend request endpoint ready
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Friend request to ${user.name} will be implemented'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}