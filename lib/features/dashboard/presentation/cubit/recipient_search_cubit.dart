import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:strung/features/dashboard/presentation/sample_recipients.dart';

/// Finds people by name or username. Searches the sample people until there is
/// an endpoint to call.
class RecipientSearchCubit extends Cubit<RecipientSearchState> {
  RecipientSearchCubit() : super(const RecipientSearchState());

  void search(String text) {
    final query = _normalize(text);
    emit(
      RecipientSearchState(
        query: query,
        results: query.isEmpty
            ? const []
            : SampleRecipients.all
                  .where((recipient) => _matches(recipient, query))
                  .toList(),
      ),
    );
  }

  /// Whether the username, the name or any word in it starts with [query].
  bool _matches(Recipient recipient, String query) {
    final name = _normalize(recipient.name);
    return _normalize(recipient.username).startsWith(query) ||
        name.startsWith(query) ||
        name.split(' ').any((word) => word.startsWith(query));
  }

  /// Ignores capitals, a leading @, and the accent in "kyōkotsu".
  String _normalize(String text) => text
      .trim()
      .toLowerCase()
      .replaceFirst(RegExp('^@'), '')
      .replaceAll('ō', 'o');
}

final class RecipientSearchState extends Equatable {
  const RecipientSearchState({this.query = '', this.results = const []});

  final String query;
  final List<Recipient> results;

  bool get isSearching => query.isNotEmpty;

  @override
  List<Object?> get props => [query, results];
}
