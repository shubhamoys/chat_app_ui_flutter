import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../../../core/widgets/widgets.dart';
import '../../../../shared/models/models.dart';
import '../../domain/providers/friends_provider.dart';

class FriendRequestsScreen extends ConsumerStatefulWidget {
  const FriendRequestsScreen({super.key});

  @override
  ConsumerState<FriendRequestsScreen> createState() =>
      _FriendRequestsScreenState();
}

class _FriendRequestsScreenState extends ConsumerState<FriendRequestsScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TabController _tabController;
  final RefreshController _receivedRefreshController =
      RefreshController(initialRefresh: false);
  final RefreshController _sentRefreshController =
      RefreshController(initialRefresh: false);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addObserver(this);

    // Load friend requests when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(friendsProvider.notifier).loadFriendRequests();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Refresh when app comes back to foreground
    if (state == AppLifecycleState.resumed && mounted) {
      ref.read(friendsProvider.notifier).loadFriendRequests(refresh: true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabController.dispose();
    _receivedRefreshController.dispose();
    _sentRefreshController.dispose();
    super.dispose();
  }

  Future<void> _onRefreshReceived() async {
    await ref.read(friendsProvider.notifier).loadFriendRequests(refresh: true);
    _receivedRefreshController.refreshCompleted();
  }

  Future<void> _onRefreshSent() async {
    await ref.read(friendsProvider.notifier).loadFriendRequests(refresh: true);
    _sentRefreshController.refreshCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final friendsState = ref.watch(friendsProvider);
    final receivedRequests =
        friendsState.receivedRequests.where((r) => r.isPending).toList();
    final sentRequests = friendsState.sentRequests;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Friend Requests'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref
                  .read(friendsProvider.notifier)
                  .loadFriendRequests(refresh: true);
            },
            tooltip: 'Refresh friend requests',
          ),
        ],
      ),
      body: Column(
        children: [
          // Custom tab bar in body for better readability
          Container(
            color: theme.colorScheme.surface,
            child: TabBar(
              controller: _tabController,
              tabs: [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Received'),
                      if (receivedRequests.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(minWidth: 18),
                          child: Text(
                            receivedRequests.length.toString(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Sent'),
                      if (sentRequests.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondary.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(minWidth: 18),
                          child: Text(
                            sentRequests.length.toString(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              labelColor: theme.colorScheme.primary,
              unselectedLabelColor:
                  theme.colorScheme.onSurface.withOpacity(0.6),
              indicatorColor: theme.colorScheme.primary,
            ),
          ),
          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildReceivedRequestsTab(context),
                _buildSentRequestsTab(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceivedRequestsTab(BuildContext context) {
    final friendsState = ref.watch(friendsProvider);
    final receivedRequests =
        friendsState.receivedRequests.where((r) => r.isPending).toList();

    // Show loading state
    if (friendsState.loadingState == FriendsLoadingState.loading &&
        receivedRequests.isEmpty) {
      return const LoadingIndicator(
        type: LoadingIndicatorType.circular,
        size: LoadingIndicatorSize.large,
        message: 'Loading requests...',
      );
    }

    // Show empty state
    if (receivedRequests.isEmpty) {
      return _buildEmptyReceivedState(context);
    }

    return SmartRefresher(
      controller: _receivedRefreshController,
      enablePullDown: true,
      enablePullUp: false,
      onRefresh: _onRefreshReceived,
      header: const WaterDropHeader(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: receivedRequests.length,
        itemBuilder: (context, index) {
          final request = receivedRequests[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12.0),
            child: FriendRequestCard(
              request: request,
              isReceived: true,
              onAccept: () => _handleAcceptRequest(request),
              onReject: () => _handleRejectRequest(request),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSentRequestsTab(BuildContext context) {
    final friendsState = ref.watch(friendsProvider);
    final sentRequests = friendsState.sentRequests;

    // Show loading state
    if (friendsState.loadingState == FriendsLoadingState.loading &&
        sentRequests.isEmpty) {
      return const LoadingIndicator(
        type: LoadingIndicatorType.circular,
        size: LoadingIndicatorSize.large,
        message: 'Loading requests...',
      );
    }

    // Show empty state
    if (sentRequests.isEmpty) {
      return _buildEmptySentState(context);
    }

    return SmartRefresher(
      controller: _sentRefreshController,
      enablePullDown: true,
      enablePullUp: false,
      onRefresh: _onRefreshSent,
      header: const WaterDropHeader(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: sentRequests.length,
        itemBuilder: (context, index) {
          final request = sentRequests[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12.0),
            child: FriendRequestCard(
              request: request,
              isReceived: false,
              onCancel: () => _handleCancelRequest(request),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyReceivedState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            const SizedBox(height: 16),
            Text(
              'No friend requests',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'When someone sends you a friend request, it will appear here',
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

  Widget _buildEmptySentState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.send_outlined,
              size: 64,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            const SizedBox(height: 16),
            Text(
              'No sent requests',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Friend requests you send will be tracked here',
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

  Future<void> _handleAcceptRequest(FriendRequest request) async {
    await ref.read(friendsProvider.notifier).updateFriendRequest(
          request.id,
          FriendRequestAction.accepted,
        );
  }

  Future<void> _handleRejectRequest(FriendRequest request) async {
    await ref.read(friendsProvider.notifier).updateFriendRequest(
          request.id,
          FriendRequestAction.rejected,
        );
  }

  Future<void> _handleCancelRequest(FriendRequest request) async {
    // Cancel is essentially rejecting your own sent request
    await ref.read(friendsProvider.notifier).updateFriendRequest(
          request.id,
          FriendRequestAction.rejected,
        );
  }
}
