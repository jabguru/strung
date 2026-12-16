import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:strung/features/dashboard/data/models/recipient.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';

/// The people shown before searching. These are the newest customers, until
/// there is an endpoint for saved and recent recipients.
class SuggestedRecipientsCubit extends Cubit<SuggestedRecipientsState> {
  final DashboardRepository _repository;

  /// Left out, since nobody can send money to themselves.
  final String? _userId;

  SuggestedRecipientsCubit({required this._repository, this._userId})
    : super(SuggestedRecipientsLoading());

  static const savedCount = 6;
  static const recentCount = 3;

  Future<void> load() async {
    emit(SuggestedRecipientsLoading());
    final res = await _repository.getRecipients();
    if (isClosed) return;
    emit(
      res.fold((_) => SuggestedRecipientsError(), (all) {
        final people = all.where((person) => person.id != _userId);
        return SuggestedRecipientsSuccess(
          saved: people.take(savedCount).toList(),
          recent: people.skip(savedCount).take(recentCount).toList(),
        );
      }),
    );
  }
}

sealed class SuggestedRecipientsState extends Equatable {
  const SuggestedRecipientsState();
  @override
  List<Object?> get props => [];
}

final class SuggestedRecipientsLoading extends SuggestedRecipientsState {}

final class SuggestedRecipientsSuccess extends SuggestedRecipientsState {
  final List<RecipientModel> saved;
  final List<RecipientModel> recent;
  const SuggestedRecipientsSuccess({required this.saved, required this.recent});
  @override
  List<Object?> get props => [saved, recent];
}

final class SuggestedRecipientsError extends SuggestedRecipientsState {}
