import 'package:flutter_bloc/flutter_bloc.dart';

/// Whether the balance is shown, shared by every screen that has one so that
/// hiding it on one hides it on all.
class BalanceVisibilityCubit extends Cubit<bool> {
  BalanceVisibilityCubit() : super(true);

  void toggle() => emit(!state);
}
