import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/repos/glass_card_repo.dart';

class CardCubit extends Cubit<List<GlassCardEntity>> {
  final GlassCardRepository repository;
  CardCubit(this.repository) : super([]);

  void loadCards() async => emit(await repository.fetchCards());
}
