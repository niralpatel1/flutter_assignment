import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/employee_model.dart';
import '../../data/repositories/employee_repository.dart';

// ── State ─────────────────────────────────────────────────

class EmployeeState {
  final List<EmployeeModel> allEmployees;
  final List<EmployeeModel> filteredEmployees;
  final bool isLoading;
  final bool isFetchingMore;
  final String? error;
  final int currentPage;
  final int totalPages;
  final bool hasMore;
  final String searchQuery;

  const EmployeeState({
    this.allEmployees = const [],
    this.filteredEmployees = const [],
    this.isLoading = false,
    this.isFetchingMore = false,
    this.error,
    this.currentPage = 1,
    this.totalPages = 1,
    this.hasMore = true,
    this.searchQuery = '',
  });

  EmployeeState copyWith({
    List<EmployeeModel>? allEmployees,
    List<EmployeeModel>? filteredEmployees,
    bool? isLoading,
    bool? isFetchingMore,
    String? error,
    int? currentPage,
    int? totalPages,
    bool? hasMore,
    String? searchQuery,
  }) =>
      EmployeeState(
        allEmployees: allEmployees ?? this.allEmployees,
        filteredEmployees: filteredEmployees ?? this.filteredEmployees,
        isLoading: isLoading ?? this.isLoading,
        isFetchingMore: isFetchingMore ?? this.isFetchingMore,
        error: error,
        currentPage: currentPage ?? this.currentPage,
        totalPages: totalPages ?? this.totalPages,
        hasMore: hasMore ?? this.hasMore,
        searchQuery: searchQuery ?? this.searchQuery,
      );
}

// ── Notifier ──────────────────────────────────────────────

class EmployeeNotifier extends StateNotifier<EmployeeState> {
  final EmployeeRepository _repo;

  EmployeeNotifier(this._repo) : super(const EmployeeState()) {
    fetchEmployees();
  }

  /// Initial / refresh load — resets to page 1
  Future<void> fetchEmployees() async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      currentPage: 1,
      allEmployees: [],
    );
    try {
      final result = await _repo.getEmployees(1);
      state = state.copyWith(
        isLoading: false,
        allEmployees: result.employees,
        filteredEmployees: result.employees,
        totalPages: result.totalPages,
        currentPage: 1,
        hasMore: 1 < result.totalPages,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Load next page (infinite scroll)
  Future<void> loadMore() async {
    if (state.isFetchingMore || !state.hasMore || state.searchQuery.isNotEmpty) {
      return;
    }
    final nextPage = state.currentPage + 1;
    state = state.copyWith(isFetchingMore: true, error: null);
    try {
      final result = await _repo.getEmployees(nextPage);
      final merged = [...state.allEmployees, ...result.employees];
      state = state.copyWith(
        isFetchingMore: false,
        allEmployees: merged,
        filteredEmployees: merged,
        currentPage: nextPage,
        totalPages: result.totalPages,
        hasMore: nextPage < result.totalPages,
      );
    } catch (e) {
      state = state.copyWith(
        isFetchingMore: false,
        error: e.toString(),
      );
    }
  }

  /// Add a new employee via POST
  Future<bool> addEmployee(String name, String job) async {
    try {
      final newEmployee = await _repo.addEmployee(name, job);
      state = state.copyWith(
        allEmployees: [newEmployee, ...state.allEmployees],
        filteredEmployees: state.searchQuery.isEmpty
            ? [newEmployee, ...state.allEmployees]
            : state.filteredEmployees,
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  /// Filter employees by name query
  void search(String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) {
      state = state.copyWith(
        searchQuery: '',
        filteredEmployees: state.allEmployees,
      );
    } else {
      final filtered = state.allEmployees
          .where((e) => e.fullName.toLowerCase().contains(trimmed))
          .toList();
      state = state.copyWith(
        searchQuery: trimmed,
        filteredEmployees: filtered,
      );
    }
  }
}

// ── Providers ─────────────────────────────────────────────

final employeeRepositoryProvider = Provider<EmployeeRepository>(
      (_) => EmployeeRepository(),
);

final employeeProvider =
StateNotifierProvider<EmployeeNotifier, EmployeeState>(
      (ref) => EmployeeNotifier(ref.read(employeeRepositoryProvider)),
);