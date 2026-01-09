import '../../domain/entities/card_entity.dart';
import '../../domain/repos/glass_card_repo.dart';

class GlassCardRepoImpl implements GlassCardRepository {
  @override
  Future<List<GlassCardEntity>> fetchCards() async {
    await Future.delayed(const Duration(milliseconds: 1000));
    return [
      GlassCardEntity(
        title: "AURORA",
        subtitle: "POLAR LIGHTS",
        description:
            "Frosted veils ripple across a midnight sky, refracting neon beams across ice fields below.",
        tags: const ["Iridescent", "Glacial", "North"],
        imageUrl:
            "https://images.unsplash.com/photo-1531306728370-e2ebd9d7bb99",
        accentColor: 0xFF7C83FD,
      ),
      GlassCardEntity(
        title: "NEBULA",
        subtitle: "STELLAR BLOOM",
        description:
            "An interstellar bloom of dust and ionized gas, suspended in zero gravity and painted by starlight.",
        tags: const ["Deep Space", "Magenta", "Dust"],
        imageUrl:
            "https://images.unsplash.com/photo-1464802686167-b939a6910659",
        accentColor: 0xFFFF7AC7,
      ),
      GlassCardEntity(
        title: "COSMOS",
        subtitle: "VOID SONG",
        description:
            "A lattice of constellations stretching past the horizon, humming with cosmic microwave whispers.",
        tags: const ["Constellations", "Signal", "Far"],
        imageUrl:
            "https://images.unsplash.com/photo-1506318137071-a8e063b4b477",
        accentColor: 0xFF5BF4FF,
      ),
      GlassCardEntity(
        title: "PRISM",
        subtitle: "LIGHT SCULPT",
        description:
            "Glass shards suspended in time bend sunrise beams into a spectrum of razor-thin color bands.",
        tags: const ["Spectrum", "Sharp", "Refraction"],
        imageUrl:
            "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee",
        accentColor: 0xFFFFC857,
      ),
      GlassCardEntity(
        title: "TIDAL",
        subtitle: "LUNAR PULL",
        description:
            "Moonlit waves crash against obsidian rock, leaving phosphorescent trails that glow and fade.",
        tags: const ["Ocean", "Moon", "Glow"],
        imageUrl:
            "https://images.unsplash.com/photo-1507525428034-b723cf961d3e",
        accentColor: 0xFF52D1DC,
      ),
    ];
  }
}
