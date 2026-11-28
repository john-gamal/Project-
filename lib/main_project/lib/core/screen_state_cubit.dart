import 'package:flutter_bloc/flutter_bloc.dart';

class ScreenUiState {
  const ScreenUiState(this.values, this.revision);

  final Map<String, Object?> values;
  final int revision;

  T read<T>(String key) => values[key] as T;
}

class ScreenStateCubit extends Cubit<ScreenUiState> {
  ScreenStateCubit([Map<String, Object?> initial = const {}])
      : super(ScreenUiState(Map.unmodifiable(initial), 0));

  T read<T>(String key) => state.read<T>(key);

  void set(String key, Object? value) => change({key: value});

  void change(Map<String, Object?> values) {
    emit(ScreenUiState(
      Map.unmodifiable({...state.values, ...values}),
      state.revision + 1,
    ));
  }

  void refresh() => emit(ScreenUiState(state.values, state.revision + 1));
}
