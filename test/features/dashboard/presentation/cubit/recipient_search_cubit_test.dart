import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/dashboard/data/models/recipient.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:strung/features/dashboard/presentation/cubit/recipient_search_cubit.dart';

import '../../../../sample_recipients.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late MockDashboardRepository repository;

  setUp(() => repository = MockDashboardRepository());

  void stub(String search, List<String> names) => when(
    () => repository.getRecipients(search: search),
  ).thenAnswer((_) async => Right([for (final n in names) sampleRecipient(n)]));

  List<String> names(RecipientSearchCubit cubit) => [
    for (final person in cubit.state.results) person.name,
  ];

  testWidgets('searches once typing stops, without the user', (tester) async {
    stub('sam', ['Sam Hunt', 'me']);
    final cubit = RecipientSearchCubit(repository: repository, userId: 'me');
    addTearDown(cubit.close);

    for (final text in ['s', 'sa', '@sam ']) {
      cubit.search(text);
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(cubit.state.status, RecipientSearchStatus.loading);
    verifyNever(() => repository.getRecipients(search: any(named: 'search')));

    await tester.pump(RecipientSearchCubit.pause);
    expect(cubit.state.status, RecipientSearchStatus.success);
    expect(names(cubit), ['Sam Hunt']);
    verify(() => repository.getRecipients(search: 'sam')).called(1);
    verifyNoMoreInteractions(repository);
  });

  testWidgets('ignores the answer to an older search', (tester) async {
    final slow = Completer<Either<Failure, List<RecipientModel>>>();
    when(() => repository.getRecipients(search: 'a'))
        .thenAnswer((_) => slow.future);
    stub('ab', ['Abby']);
    final cubit = RecipientSearchCubit(repository: repository);
    addTearDown(cubit.close);

    cubit.search('a');
    await tester.pump(RecipientSearchCubit.pause);
    cubit.search('ab');
    await tester.pump(RecipientSearchCubit.pause);
    slow.complete(Right([sampleRecipient('Adam')]));
    await tester.pump();
    expect(names(cubit), ['Abby']);
  });

  testWidgets('can be tried again', (tester) async {
    when(() => repository.getRecipients(search: 'sam'))
        .thenAnswer((_) async => const Left(Failure()));
    final cubit = RecipientSearchCubit(repository: repository);
    addTearDown(cubit.close);
    cubit.search('sam');
    await tester.pump(RecipientSearchCubit.pause);
    expect(cubit.state.status, RecipientSearchStatus.error);

    stub('sam', ['Sam Hunt']);
    cubit.retry();
    await tester.pump();
    expect(names(cubit), ['Sam Hunt']);
  });

  testWidgets('clearing the text ends the search', (tester) async {
    final cubit = RecipientSearchCubit(repository: repository);
    addTearDown(cubit.close);
    cubit
      ..search('s')
      ..search(' @');
    expect(cubit.state, const RecipientSearchState());
    await tester.pump(RecipientSearchCubit.pause);
    verifyZeroInteractions(repository);
  });
}
