import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/network/api_exception.dart';
import '../models/call_item.dart';
import '../models/call_list.dart';
import '../models/list_details.dart';
import '../services/list_service.dart';
import 'auth_provider.dart';

final listServiceProvider = Provider<ListService>(
  (ref) => ListService(ref.read(apiClientProvider)),
);

class ListState {
  final List<CallList> lists;
  final CallList? selectedList;
  final ListDetails? details;
  final bool isLoading;
  final bool isDetailsLoading;
  final String? errorMessage;

  const ListState({
    this.lists = const [],
    this.selectedList,
    this.details,
    this.isLoading = false,
    this.isDetailsLoading = false,
    this.errorMessage,
  });

  ListState copyWith({
    List<CallList>? lists,
    CallList? selectedList,
    bool clearSelectedList = false,
    ListDetails? details,
    bool clearDetails = false,
    bool? isLoading,
    bool? isDetailsLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ListState(
      lists: lists ?? this.lists,
      selectedList:
          clearSelectedList ? null : (selectedList ?? this.selectedList),
      details: clearDetails ? null : (details ?? this.details),
      isLoading: isLoading ?? this.isLoading,
      isDetailsLoading: isDetailsLoading ?? this.isDetailsLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ListNotifier extends StateNotifier<ListState> {
  ListNotifier(this._listService) : super(const ListState());

  final ListService _listService;

  Future<void> loadLists(String userId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final lists = await _listService.getLists(userId);
      state = state.copyWith(lists: lists, isLoading: false);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load calling lists.',
      );
    }
  }

  Future<void> selectList(CallList list) async {
    state = state.copyWith(
      selectedList: list,
      isDetailsLoading: true,
      clearError: true,
    );
    try {
      final details = await _listService.getListDetails(list.id);
      state = state.copyWith(details: details, isDetailsLoading: false);
    } on ApiException catch (e) {
      state = state.copyWith(isDetailsLoading: false, errorMessage: e.message);
    } catch (_) {
      state = state.copyWith(
        isDetailsLoading: false,
        errorMessage: 'Failed to load list details.',
      );
    }
  }

  Future<void> refresh(String userId) async {
    final current = state.selectedList;
    if (current != null) {
      await selectList(current);
    } else {
      await loadLists(userId);
    }
  }

  /// Populates realistic sample data matching the Postman schema when the mock API is offline.
  void loadDemoList() {
    const demoList = CallList(
      id: '68626fb697757cb741f449b9',
      name: 'Test List',
      agents: [],
      clientId: '68626f9497757cb741f449b0',
    );
    const demoDetails = ListDetails(
      pending: 28,
      called: 22,
      rescheduled: 9,
      calls: [
        CallItem(
          firstName: 'Danielle',
          lastName: 'Johnson',
          phone: '1000000000',
          email: 'donaldgarcia@mcclain.com',
          company: 'Henderson, Ramirez and Lewis',
          status: 'called',
          calledAt: '2025-06-22 19:41:31',
          duration: 17,
          feedback: 'Needs follow-up',
        ),
        CallItem(
          firstName: 'Sandra',
          lastName: 'Miller',
          phone: '1000000001',
          email: 'janetwilliams@gmail.com',
          company: 'Daniel, Martin and Gray',
          status: 'called',
          calledAt: '2025-06-22 16:07:31',
          duration: 4,
          feedback: 'Neutral',
        ),
        CallItem(
          firstName: 'Sherri',
          lastName: 'Walter',
          phone: '1000000002',
          email: 'pfoster@thomas-taylor.net',
          company: 'King, Tran and Dunlap',
          status: 'pending',
        ),
        CallItem(
          firstName: 'Jennifer',
          lastName: 'Reed',
          phone: '1000000046',
          email: 'ilewis@yahoo.com',
          company: 'Allen, Williams and Stein',
          status: 'rescheduled',
          calledAt: '2025-06-10 12:52:31',
          rescheduledAt: '2025-06-29 16:07:31',
          duration: 28,
          feedback: 'Satisfied',
        ),
      ],
    );
    state = state.copyWith(
      lists: const [demoList],
      selectedList: demoList,
      details: demoDetails,
      isLoading: false,
      isDetailsLoading: false,
      clearError: true,
    );
  }

  void reset() {
    state = const ListState();
  }
}

final listProvider = StateNotifierProvider<ListNotifier, ListState>((ref) {
  return ListNotifier(ref.read(listServiceProvider));
});
