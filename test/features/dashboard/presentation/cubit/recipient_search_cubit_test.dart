import 'package:flutter_test/flutter_test.dart';
import 'package:strung/features/dashboard/presentation/cubit/recipient_search_cubit.dart';

void main() {
  late RecipientSearchCubit cubit;

  setUp(() => cubit = RecipientSearchCubit());
  tearDown(() => cubit.close());

  final cases = <String, List<String>>{
    's': ['Shunsui Kyoraku', 'Sam Hunt', 'Sarah Hill', 'Sali'],
    // Any word in the name, whatever the capitals.
    'KYOR': ['Shunsui Kyoraku'],
    'sam hunt': ['Sam Hunt'],
    // Usernames, with or without the @ and the accent.
    'pinky': ['Theresa Henry', 'Sarah Hill'],
    '@mathew': ['Mathew'],
    'kyokotsu': ['Shunsui Kyoraku'],
    'kyōkotsu': ['Shunsui Kyoraku'],
    'zzz': [],
  };

  cases.forEach((text, names) {
    test('"$text" finds $names', () {
      cubit.search(text);

      expect(cubit.state.isSearching, isTrue);
      expect([for (final r in cubit.state.results) r.name], names);
    });
  });

  test('clearing the text ends the search', () {
    cubit
      ..search('s')
      ..search(' ');
    expect(cubit.state, const RecipientSearchState());
    expect(cubit.state.isSearching, isFalse);
  });
}
