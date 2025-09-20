import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dio/dio.dart';

import '../../../../shared/models/models.dart';
import '../../../../core/services/api_client.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/services/websocket_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/utils/error_handler.dart';
import '../../../auth/domain/providers/auth_provider.dart';

enum FriendsLoadingState {
  idle,
  loading,
  refreshing,
  searching,
  sendingRequest,
  updatingRequest,
  error,
}

class FriendsState {
  final List<User> friends;
  final List<FriendRequest> sentRequests;
  final List<FriendRequest> receivedRequests;
  final List<User> searchResults;
  final FriendsLoadingState loadingState;
  final String? error;
  final int totalCount;
  final int currentPage;
  final bool hasMore;

  const FriendsState({
    this.friends = const [],
    this.sentRequests = const [],
    this.receivedRequests = const [],
    this.searchResults = const [],
    this.loadingState = FriendsLoadingState.idle,
    this.error,
    this.totalCount = 0,
    this.currentPage = 1,
    this.hasMore = true,
  });

  FriendsState copyWith({
    List<User>? friends,
    List<FriendRequest>? sentRequests,
    List<FriendRequest>? receivedRequests,
    List<User>? searchResults,
    FriendsLoadingState? loadingState,
    String? error,
    int? totalCount,
    int? currentPage,
    bool? hasMore,
  }) {
    return FriendsState(
      friends: friends ?? this.friends,
      sentRequests: sentRequests ?? this.sentRequests,
      receivedRequests: receivedRequests ?? this.receivedRequests,
      searchResults: searchResults ?? this.searchResults,
      loadingState: loadingState ?? this.loadingState,
      error: error ?? this.error,
      totalCount: totalCount ?? this.totalCount,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  int get totalPendingRequests => receivedRequests.where((r) => r.isPending).length;
  bool get isEmpty => friends.isEmpty && loadingState != FriendsLoadingState.loading;

  @override
  String toString() {
    return 'FriendsState(friends: ${friends.length}, sent: ${sentRequests.length}, received: ${receivedRequests.length}, loadingState: $loadingState, totalCount: $totalCount)';
  }
}

class FriendsNotifier extends StateNotifier<FriendsState> {
  late final ApiService _apiService;
  late final StorageService _storageService;
  late final WebSocketService _webSocketService;
  late final NotificationService _notificationService;
  late final Ref _ref;

  StreamSubscription? _friendStatusChangeSubscription;

  FriendsNotifier(this._ref) : super(const FriendsState()) {
    // Initialize services
    _apiService = ApiService.instance;
    _storageService = StorageService.instance;
    _webSocketService = WebSocketService.instance;
    _notificationService = NotificationService.instance;
  }

  void _setupWebSocketListeners() {
    try {
      // Only set up listeners if not already set up
      if (_friendStatusChangeSubscription == null) {
        // Listen for friend status changes (online/offline, new requests)
        _friendStatusChangeSubscription = _webSocketService.friendStatusChangeStream.listen((data) {
          _handleFriendStatusChange(data);
        });
      }
    } catch (e) {
      print('[Friends] Error setting up WebSocket listeners: $e');
    }
  }

  void _loadCachedFriendsOnly() {
    try {
      // Only load cached friends immediately to avoid provider dependency issues
      final cachedFriends = _storageService.getCachedFriends();
      if (cachedFriends != null && cachedFriends.isNotEmpty) {
        state = state.copyWith(friends: cachedFriends);
      }
    } catch (e) {
      print('[Friends] Error loading cached friends: $e');
    }
  }

  // This method is called from the UI when the friends screen is actually accessed
  Future<void> initializeFriends() async {
    if (state.loadingState != FriendsLoadingState.idle) {
      return; // Already initialized or loading
    }

    try {
      // Set up WebSocket listeners
      _setupWebSocketListeners();

      // Load cached friends first
      _loadCachedFriendsOnly();

      // Load cached friend requests
      final cachedRequests = _storageService.getCachedFriendRequests();
      if (cachedRequests != null && cachedRequests.isNotEmpty) {
        final currentUser = _ref.read(currentUserProvider);
        if (currentUser != null) {
          final sent = cachedRequests.where((r) => r.isSentBy(currentUser.id)).toList();
          final received = cachedRequests.where((r) => r.isReceivedBy(currentUser.id)).toList();

          state = state.copyWith(
            sentRequests: sent,
            receivedRequests: received,
          );
        }
      }

      // Load friends from API (refresh to replace cached data, no success message on init)
      await loadFriends(refresh: true, showSuccessMessage: false);
    } catch (e) {
      print('[Friends] Error initializing friends: $e');
      final errorMessage = ErrorHandler.getErrorMessage(e);
      state = state.copyWith(
        loadingState: FriendsLoadingState.error,
        error: errorMessage,
      );
    }
  }

  // Load friends list
  Future<void> loadFriends({
    String sort = 'mrc',
    int limit = 20,
    int page = 1,
    bool refresh = false,
    bool showSuccessMessage = true,
    String? search,
  }) async {
    if (refresh) {
      state = state.copyWith(loadingState: FriendsLoadingState.refreshing);
    } else if (state.loadingState == FriendsLoadingState.loading) {
      return; // Already loading
    } else {
      state = state.copyWith(loadingState: FriendsLoadingState.loading);
    }

    try {
      final queryDto = GetFriendsQueryDto(
        sort: sort,
        limit: limit,
        page: page,
        search: search,
      );

      final response = await _apiService.client.getFriends(queryDto.toQueryParameters());

      if (response.success && response.data != null) {
        try {
          // Parse the response according to the new API structure
          final friendsResponse = GetFriendsResponseDto.fromJson(response.data!);

          final newFriends = refresh || page == 1
              ? friendsResponse.friends
              : _deduplicateFriends([...state.friends, ...friendsResponse.friends]);

          final hasMore = friendsResponse.currentCount == limit &&
                          newFriends.length < friendsResponse.totalCount;

          state = state.copyWith(
            friends: newFriends,
            loadingState: FriendsLoadingState.idle,
            totalCount: friendsResponse.totalCount,
            currentPage: page,
            hasMore: hasMore,
          );

          // Cache friends
          await _storageService.saveFriends(newFriends);

          if (refresh && showSuccessMessage && friendsResponse.friends.isNotEmpty) {
            await _notificationService.showSuccess('Friends list updated');
          }
        } catch (e) {
          print('[Friends] Response parsing error: $e');
          await _notificationService.showError('Unable to load friends list. Please try again.');
          state = state.copyWith(
            loadingState: FriendsLoadingState.error,
            error: 'Unable to load friends list. Please try again.',
          );
          return;
        }
      } else {
        await _notificationService.showError(response.message);
        state = state.copyWith(
          loadingState: FriendsLoadingState.error,
          error: response.message,
        );
      }
    } on DioException catch (e) {
      final errorMessage = ErrorHandler.getDioErrorMessage(e);
      await _notificationService.showError(errorMessage);
      state = state.copyWith(
        loadingState: FriendsLoadingState.error,
        error: errorMessage,
      );
    } catch (e) {
      final errorMessage = ErrorHandler.getErrorMessage(e);
      await _notificationService.showError(errorMessage);
      state = state.copyWith(
        loadingState: FriendsLoadingState.error,
        error: errorMessage,
      );
    }
  }

  // Load more friends (pagination)
  Future<void> loadMoreFriends() async {
    if (!state.hasMore || state.loadingState == FriendsLoadingState.loading) return;

    await loadFriends(
      page: state.currentPage + 1,
      refresh: false,
    );
  }

  // Refresh friends list
  Future<void> refreshFriends() async {
    await loadFriends(refresh: true);
  }

  // Load friend requests
  Future<void> loadFriendRequests({bool refresh = false}) async {
    if (refresh) {
      state = state.copyWith(loadingState: FriendsLoadingState.refreshing);
    } else {
      state = state.copyWith(loadingState: FriendsLoadingState.loading);
    }

    try {
      final currentUser = _ref.read(currentUserProvider);
      if (currentUser == null) {
        state = state.copyWith(
          loadingState: FriendsLoadingState.error,
          error: 'User not authenticated',
        );
        return;
      }

      // Load sent requests
      final sentResponse = await _apiService.client.getFriendRequests({
        'type': 'sent',
        'populate': 'to',
        'limit': '50',
        'sort': 'mrc', // most recent created
      });

      // Load received requests
      final receivedResponse = await _apiService.client.getFriendRequests({
        'type': 'received',
        'populate': 'from',
        'limit': '50',
        'sort': 'mrc', // most recent created
      });

      List<FriendRequest> sent = [];
      List<FriendRequest> received = [];

      if (sentResponse.success && sentResponse.data != null) {
        final sentList = sentResponse.getDataList<FriendRequest>('friendRequests', FriendRequest.fromJson);
        if (sentList != null) sent = sentList;
      }

      if (receivedResponse.success && receivedResponse.data != null) {
        final receivedList = receivedResponse.getDataList<FriendRequest>('friendRequests', FriendRequest.fromJson);
        if (receivedList != null) received = receivedList;
      }

      state = state.copyWith(
        sentRequests: sent,
        receivedRequests: received,
        loadingState: FriendsLoadingState.idle,
      );

      // Cache all requests
      final allRequests = [...sent, ...received];
      await _storageService.saveFriendRequests(allRequests);

    } on DioException catch (e) {
      final errorMessage = ErrorHandler.getDioErrorMessage(e);
      state = state.copyWith(
        loadingState: FriendsLoadingState.error,
        error: errorMessage,
      );
    } catch (e) {
      final errorMessage = ErrorHandler.getErrorMessage(e);
      state = state.copyWith(
        loadingState: FriendsLoadingState.error,
        error: errorMessage,
      );
    }
  }

  // Search users
  Future<void> searchUsers(String query) async {
    if (query.trim().isEmpty) {
      state = state.copyWith(searchResults: []);
      return;
    }

    state = state.copyWith(loadingState: FriendsLoadingState.searching);

    try {
      final currentUser = _ref.read(currentUserProvider);
      final queryDto = GetUsersQueryDto(
        search: query.trim(),
        excludeUserId: currentUser?.id,
        limit: 20,
        page: 1,
      );

      final response = await _apiService.client.searchUsers(queryDto.toQueryParameters());

      if (response.success && response.data != null) {
        try {
          // Parse the response according to the new API structure
          final usersResponse = GetUsersResponseDto.fromJson(response.data!);

          state = state.copyWith(
            searchResults: usersResponse.users,
            loadingState: FriendsLoadingState.idle,
          );
        } catch (e) {
          print('[Friends] Search response parsing error: $e');
          state = state.copyWith(
            searchResults: [],
            loadingState: FriendsLoadingState.error,
            error: 'Unable to process search results. Please try again.',
          );
          return;
        }
      } else {
        state = state.copyWith(
          searchResults: [],
          loadingState: FriendsLoadingState.error,
          error: response.message,
        );
      }
    } on DioException catch (e) {
      final errorMessage = ErrorHandler.getDioErrorMessage(e);
      state = state.copyWith(
        searchResults: [],
        loadingState: FriendsLoadingState.error,
        error: errorMessage,
      );
    } catch (e) {
      final errorMessage = ErrorHandler.getErrorMessage(e);
      state = state.copyWith(
        searchResults: [],
        loadingState: FriendsLoadingState.error,
        error: errorMessage,
      );
    }
  }

  // Clear search results
  void clearSearchResults() {
    state = state.copyWith(searchResults: []);
  }

  // Send friend request
  Future<bool> sendFriendRequest(String toUserId) async {
    state = state.copyWith(loadingState: FriendsLoadingState.sendingRequest);

    try {
      final sendFriendRequestDto = SendFriendRequestDto(toUserId: toUserId);
      final response = await _apiService.client.sendFriendRequest(sendFriendRequestDto);

      if (response.success && response.data != null) {
        // Add to sent requests
        final newRequest = response.getData<FriendRequest>('friendRequests', FriendRequest.fromJson);
        if (newRequest != null) {
          final updatedSentRequests = [...state.sentRequests, newRequest];
          state = state.copyWith(
            sentRequests: updatedSentRequests,
            loadingState: FriendsLoadingState.idle,
          );

          // Update cache
          final allRequests = [...updatedSentRequests, ...state.receivedRequests];
          await _storageService.saveFriendRequests(allRequests);
        }

        await _notificationService.showSuccess(response.message);
        return true;
      } else {
        await _notificationService.showError(response.message);
        state = state.copyWith(
          loadingState: FriendsLoadingState.error,
          error: response.message,
        );
        return false;
      }
    } on DioException catch (e) {
      final errorMessage = ErrorHandler.getDioErrorMessage(e);
      await _notificationService.showError(errorMessage);
      state = state.copyWith(
        loadingState: FriendsLoadingState.error,
        error: errorMessage,
      );
      return false;
    } catch (e) {
      final errorMessage = ErrorHandler.getErrorMessage(e);
      await _notificationService.showError(errorMessage);
      state = state.copyWith(
        loadingState: FriendsLoadingState.error,
        error: errorMessage,
      );
      return false;
    }
  }

  // Accept/Reject friend request
  Future<bool> updateFriendRequest(String requestId, FriendRequestAction action) async {
    state = state.copyWith(loadingState: FriendsLoadingState.updatingRequest);

    try {
      final updateDto = UpdateFriendRequestDto(status: action);
      final response = await _apiService.client.updateFriendRequest(requestId, updateDto);

      if (response.success) {
        // Update the request in received requests
        final updatedReceived = state.receivedRequests.map((request) {
          if (request.id == requestId) {
            return request.copyWith(
              status: action == FriendRequestAction.accepted 
                  ? FriendRequestStatus.accepted 
                  : FriendRequestStatus.rejected,
            );
          }
          return request;
        }).toList();

        state = state.copyWith(
          receivedRequests: updatedReceived,
          loadingState: FriendsLoadingState.idle,
        );

        // If accepted, refresh friends list
        if (action == FriendRequestAction.accepted) {
          await loadFriends(refresh: true);
          await _notificationService.showSuccess('Friend request accepted!');
        } else {
          await _notificationService.showInfo('Friend request declined');
        }

        // Update cache
        final allRequests = [...state.sentRequests, ...updatedReceived];
        await _storageService.saveFriendRequests(allRequests);

        return true;
      } else {
        await _notificationService.showError(response.message);
        state = state.copyWith(
          loadingState: FriendsLoadingState.error,
          error: response.message,
        );
        return false;
      }
    } on DioException catch (e) {
      final errorMessage = ErrorHandler.getDioErrorMessage(e);
      await _notificationService.showError(errorMessage);
      state = state.copyWith(
        loadingState: FriendsLoadingState.error,
        error: errorMessage,
      );
      return false;
    } catch (e) {
      final errorMessage = ErrorHandler.getErrorMessage(e);
      await _notificationService.showError(errorMessage);
      state = state.copyWith(
        loadingState: FriendsLoadingState.error,
        error: errorMessage,
      );
      return false;
    }
  }

  // Check if user is already a friend
  bool isFriend(String userId) {
    return state.friends.any((friend) => friend.id == userId);
  }

  // Check if friend request already sent
  bool hasRequestSent(String userId) {
    return state.sentRequests.any((request) => 
        request.toUserId == userId && request.isPending);
  }

  // Check if friend request received from user
  bool hasRequestReceived(String userId) {
    return state.receivedRequests.any((request) => 
        request.fromUserId == userId && request.isPending);
  }

  // Handle friend status changes from WebSocket
  void _handleFriendStatusChange(Map<String, dynamic> data) {
    final type = data['type'] as String?;
    
    if (type == 'friend_request') {
      // New friend request received
      _handleNewFriendRequest(data);
    } else if (type == 'friend_request_accepted') {
      // Friend request accepted
      _handleFriendRequestAccepted(data);
    } else if (type == 'user_online' || type == 'user_offline') {
      // Friend online status changed
      _handleFriendOnlineStatusChange(data);
    }
  }

  void _handleNewFriendRequest(Map<String, dynamic> data) {
    try {
      final requestData = data['friendRequest'] as Map<String, dynamic>?;
      if (requestData != null) {
        final friendRequest = FriendRequest.fromJson(requestData);
        
        final updatedReceived = [...state.receivedRequests, friendRequest];
        state = state.copyWith(receivedRequests: updatedReceived);

        // Update cache
        final allRequests = [...state.sentRequests, ...updatedReceived];
        _storageService.saveFriendRequests(allRequests);

        _notificationService.showInfo('New friend request from ${friendRequest.fromUserName}');
      }
    } catch (e) {
      print('[Friends] Error handling new friend request: $e');
    }
  }

  void _handleFriendRequestAccepted(Map<String, dynamic> data) {
    final requestId = data['requestId'] as String?;
    if (requestId != null) {
      // Update sent requests
      final updatedSent = state.sentRequests.map((request) {
        if (request.id == requestId) {
          return request.copyWith(status: FriendRequestStatus.accepted);
        }
        return request;
      }).toList();

      state = state.copyWith(sentRequests: updatedSent);
      
      // Refresh friends list
      loadFriends(refresh: true);
      _notificationService.showSuccess('Your friend request was accepted!');
    }
  }

  void _handleFriendOnlineStatusChange(Map<String, dynamic> data) {
    final userId = data['userId'] as String?;
    final isOnline = data['isOnline'] as bool?;
    
    if (userId != null && isOnline != null) {
      // Update friend's online status
      final updatedFriends = state.friends.map((friend) {
        if (friend.id == userId) {
          return friend.copyWith(isOnline: isOnline);
        }
        return friend;
      }).toList();

      state = state.copyWith(friends: updatedFriends);
      
      // Update cache
      _storageService.saveFriends(updatedFriends);
    }
  }

  // Clear error state
  void clearError() {
    if (state.loadingState == FriendsLoadingState.error) {
      state = state.copyWith(
        loadingState: FriendsLoadingState.idle,
        error: null,
      );
    }
  }

  // Reset friends state to initial state (called on logout)
  void reset() {
    state = const FriendsState();
    _friendStatusChangeSubscription?.cancel();
    _friendStatusChangeSubscription = null;
  }

  // Helper method to remove duplicate friends based on ID
  List<User> _deduplicateFriends(List<User> friends) {
    final seen = <String>{};
    return friends.where((friend) => seen.add(friend.id)).toList();
  }

  @override
  void dispose() {
    _friendStatusChangeSubscription?.cancel();
    super.dispose();
  }
}

// Provider
final friendsProvider = StateNotifierProvider<FriendsNotifier, FriendsState>((ref) {
  return FriendsNotifier(ref);
});

// Convenience providers
final friendsListProvider = Provider<List<User>>((ref) {
  return ref.watch(friendsProvider).friends;
});

final sentRequestsProvider = Provider<List<FriendRequest>>((ref) {
  return ref.watch(friendsProvider).sentRequests;
});

final receivedRequestsProvider = Provider<List<FriendRequest>>((ref) {
  return ref.watch(friendsProvider).receivedRequests;
});

final pendingRequestsCountProvider = Provider<int>((ref) {
  return ref.watch(friendsProvider).totalPendingRequests;
});

final userSearchResultsProvider = Provider<List<User>>((ref) {
  return ref.watch(friendsProvider).searchResults;
});

final friendsLoadingStateProvider = Provider<FriendsLoadingState>((ref) {
  return ref.watch(friendsProvider).loadingState;
});