import '../entities/card_entity.dart';

abstract class GlassCardRepository {
  Future<List<GlassCardEntity>> fetchCards();
}
