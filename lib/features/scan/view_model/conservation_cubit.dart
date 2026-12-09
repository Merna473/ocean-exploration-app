import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/models/marine_friend_model.dart';

class ConservationState {
  final List<MarineFriend> friends;
  final Set<String> adopted;
  const ConservationState({required this.friends, this.adopted = const {}});

  ConservationState copyWith({Set<String>? adopted}) =>
      ConservationState(friends: friends, adopted: adopted ?? this.adopted);
}

class ConservationCubit extends Cubit<ConservationState> {
  ConservationCubit()
      : super(const ConservationState(friends: [
          MarineFriend(
            name: 'Coral Reef',
            subtitle: 'Bleaching risk is rising',
            icon: Icons.spa_rounded,
            color: Color(0xFFFF6B6B),
            health: 0.64,
          ),
          MarineFriend(
            name: 'Sea Turtle',
            subtitle: 'Threatened by plastic',
            icon: Icons.pets_rounded,
            color: Color(0xFF2ECC71),
            health: 0.82,
          ),
          MarineFriend(
            name: 'Clownfish',
            subtitle: 'Reef habitat shrinking',
            icon: Icons.set_meal_rounded,
            color: Color(0xFFFF9F1C),
            health: 0.71,
          ),
        ]));

  void toggleAdopt(String name) {
    final next = {...state.adopted};
    next.contains(name) ? next.remove(name) : next.add(name);
    emit(state.copyWith(adopted: next));
  }
}