import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../core/constants.dart';
import '../models/models.dart';

// States
abstract class TAState extends Equatable {
  const TAState();

  @override
  List<Object?> get props => [];
}

class TAInitial extends TAState {}

class TALoading extends TAState {}

class TALoaded extends TAState {
  final List<TA> tas;

  const TALoaded(this.tas);

  @override
  List<Object?> get props => [tas];
}

class TAError extends TAState {
  final String message;

  const TAError(this.message);

  @override
  List<Object?> get props => [message];
}

// Cubit
class TACubit extends Cubit<TAState> {
  TACubit() : super(TAInitial());

  Future<void> loadTAs() async {
    try {
      emit(TALoading());
      final response = await supabase.from('ta').select();
      final tas = (response as List).map((e) => TA.fromJson(e)).toList();
      emit(TALoaded(tas));
    } catch (e) {
      emit(TAError(e.toString()));
    }
  }

  Future<void> searchTAs(String query) async {
    try {
      emit(TALoading());
      final response = await supabase
          .from('ta')
          .select()
          .or(
            'fullname.ilike.%$query%,tasnn.ilike.%$query%,email.ilike.%$query%',
          );
      final tas = (response as List).map((e) => TA.fromJson(e)).toList();
      emit(TALoaded(tas));
    } catch (e) {
      emit(TAError(e.toString()));
    }
  }

  Future<void> createTA(TA ta) async {
    try {
      emit(TALoading());
      await supabase.from('ta').insert(ta.toJson());
      await loadTAs();
    } catch (e) {
      emit(TAError(e.toString()));
    }
  }

  Future<void> updateTA(String id, TA ta) async {
    try {
      emit(TALoading());
      await supabase.from('ta').update(ta.toJson()).eq('tasnn', id);
      await loadTAs();
    } catch (e) {
      emit(TAError(e.toString()));
    }
  }

  Future<void> deleteTA(String id) async {
    try {
      emit(TALoading());
      await supabase.from('ta').delete().eq('tasnn', id);
      await loadTAs();
    } catch (e) {
      emit(TAError(e.toString()));
    }
  }
}
