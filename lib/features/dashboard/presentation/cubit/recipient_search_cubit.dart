import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:strung/features/dashboard/data/models/recipient.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';

/// Finds people by name or username, shortly after typing stops.
class RecipientSearchCubit extends Cubit<RecipientSearchState> {
  final DashboardRepository _repository;

  /// Left out of the results, since nobody can send money to themselves.
  final String? _userId;

  RecipientSearchCubit({required this._repository, this._userId})
    : super(const RecipientSearchState());

  static const pause = Duration(milliseconds: 350);

  Timer? _timer;

  void search(String text) {
    final query = text.trim().replaceFirst(RegExp('^@'), '');
    if (query == state.query) return;

    _timer?.cancel();
    if (query.isEmpty) {
      emit(const RecipientSearchState());
      return;
    }
    // The last results stay up until the new ones arrive.
    emit(
      RecipientSearchState(
        query: query,
        status: RecipientSearchStatus.loading,
        results: state.results,
      ),
    );
    _timer = Timer(pause, _load);
  }

  void retry() {
    if (state.status != RecipientSearchStatus.error) return;
    emit(
      RecipientSearchState(
        query: state.query,
        status: RecipientSearchStatus.loading,
      ),
    );
    _load();
  }

  Future<void> _load() async {
    final query = state.query;
    final res = await _repository.getRecipients(search: query);
    // Something else has been typed since.
    if (isClosed || query != state.query) return;
    emit(
      res.fold(
        (_) => RecipientSearchState(
          query: query,
          status: RecipientSearchStatus.error,
        ),
        (people) => RecipientSearchState(
          query: query,
          status: RecipientSearchStatus.success,
          results: people.where((person) => person.id != _userId).toList(),
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}

enum RecipientSearchStatus { initial, loading, success, error }

final class RecipientSearchState extends Equatable {
  const RecipientSearchState({
    this.query = '',
    this.status = RecipientSearchStatus.initial,
    this.results = const [],
  });

  final String query;
  final RecipientSearchStatus status;

  /// While loading, those of the search before.
  final List<RecipientModel> results;

  bool get isSearching => query.isNotEmpty;

  @override
  List<Object?> get props => [query, status, results];
}
