import 'package:flutter_bloc/flutter_bloc.dart';

/// The transaction PIN, typed one key at a time.
class TransferPinCubit extends Cubit<String> {
  TransferPinCubit() : super('');

  static const length = 4;

  bool get isComplete => state.length == length;

  void addDigit(int digit) {
    if (!isComplete) emit('$state$digit');
  }

  void clear() => emit('');

  void deleteLast() {
    if (state.isNotEmpty) emit(state.substring(0, state.length - 1));
  }
}
