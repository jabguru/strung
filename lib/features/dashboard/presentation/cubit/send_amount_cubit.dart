import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// The amount being sent, typed one key at a time.
class SendAmountCubit extends Cubit<SendAmountState> {
  SendAmountCubit() : super(const SendAmountState());

  static const _maxWholeDigits = 9;
  static const _maxDecimals = 2;

  void addDigit(int digit) {
    final input = state.input;
    final parts = input.split('.');

    if (parts.length == 2) {
      if (parts.last.length < _maxDecimals) _update('$input$digit');
    } else if (input.isEmpty || input == '0') {
      _update('$digit');
    } else if (input.length < _maxWholeDigits) {
      _update('$input$digit');
    }
  }

  void addPoint() {
    final input = state.input;
    if (input.contains('.')) return;
    _update(input.isEmpty ? '0.' : '$input.');
  }

  void deleteLast() {
    final input = state.input;
    if (input.isEmpty) return;
    _update(input.substring(0, input.length - 1));
  }

  void reset() => _update('');

  void _update(String input) => emit(SendAmountState(input: input));
}

final class SendAmountState extends Equatable {
  const SendAmountState({this.input = ''});

  /// What has been typed, without commas: `10000.5`.
  final String input;

  double get amount => double.tryParse(input) ?? 0.0;

  /// The part before the point, with commas: `10,000`.
  String get whole {
    final digits = input.split('.').first;
    return NumberFormat('#,##0', 'en').format(int.tryParse(digits) ?? 0);
  }

  /// The decimals typed so far, with their point: `.5`.
  String get typedDecimals {
    final point = input.indexOf('.');
    return point == -1 ? '' : input.substring(point);
  }

  /// What is still to be typed to fill `.00`.
  String get untypedDecimals => '.00'.substring(typedDecimals.length);

  /// The full amount: `₦10,000.50`.
  String get formatted => '₦$whole$typedDecimals$untypedDecimals';

  @override
  List<Object?> get props => [input];
}
