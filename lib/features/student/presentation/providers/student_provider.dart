import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/student_model.dart';
import '../../data/models/subject_model.dart';
import '../../data/repositories/student_repository.dart';

// ── State ─────────────────────────────────────────────────

enum StudentFormStatus { initial, loading, success, error }

class StudentState {
  final List<SubjectModel> subjects;
  final List<String> selectedSubjectIds;
  final StudentFormStatus status;
  final String? error;
  final bool subjectsLoading;

  const StudentState({
    this.subjects = const [],
    this.selectedSubjectIds = const [],
    this.status = StudentFormStatus.initial,
    this.error,
    this.subjectsLoading = false,
  });

  StudentState copyWith({
    List<SubjectModel>? subjects,
    List<String>? selectedSubjectIds,
    StudentFormStatus? status,
    String? error,
    bool? subjectsLoading,
  }) =>
      StudentState(
        subjects: subjects ?? this.subjects,
        selectedSubjectIds: selectedSubjectIds ?? this.selectedSubjectIds,
        status: status ?? this.status,
        error: error,
        subjectsLoading: subjectsLoading ?? this.subjectsLoading,
      );
}

// ── Notifier ──────────────────────────────────────────────

class StudentNotifier extends StateNotifier<StudentState> {
  final StudentRepository _repo;

  StudentNotifier(this._repo) : super(const StudentState()) {
    loadSubjects();
  }

  Future<void> loadSubjects() async {
    state = state.copyWith(subjectsLoading: true, error: null);
    try {
      final subjects = await _repo.getSubjects();
      state = state.copyWith(subjects: subjects, subjectsLoading: false);
    } catch (e) {
      state = state.copyWith(
        subjectsLoading: false,
        error: e.toString(),
      );
    }
  }

  void toggleSubject(String id) {
    final current = List<String>.from(state.selectedSubjectIds);
    if (current.contains(id)) {
      current.remove(id);
    } else {
      current.add(id);
    }
    state = state.copyWith(selectedSubjectIds: current);
  }

  void clearSubjects() {
    state = state.copyWith(selectedSubjectIds: []);
  }

  Future<bool> saveStudent(StudentModel student) async {
    state = state.copyWith(status: StudentFormStatus.loading, error: null);
    try {
      await _repo.saveStudent(student);
      state = state.copyWith(
        status: StudentFormStatus.success,
        selectedSubjectIds: [],
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        status: StudentFormStatus.error,
        error: e.toString(),
      );
      return false;
    }
  }

  void resetStatus() {
    state = state.copyWith(status: StudentFormStatus.initial);
  }
}

// ── Providers ─────────────────────────────────────────────

final studentRepositoryProvider = Provider<StudentRepository>(
      (_) => StudentRepository(),
);

final studentProvider =
StateNotifierProvider<StudentNotifier, StudentState>(
      (ref) => StudentNotifier(ref.read(studentRepositoryProvider)),
);