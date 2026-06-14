/// The celebration types the app supports, used by the first-launch picker and
/// the seeder. Pure data — no DB. Display names are Turkmen literals for now
/// (l10n is a later pass).
enum CelebrationGroup { toylar, dini, beyleki }

class PresetEvent {
  final String name;
  final String? side; // 'joint' | 'bride' | 'groom' | null
  const PresetEvent(this.name, [this.side]);
}

class PresetCategory {
  final String name;
  const PresetCategory(this.name);
}

class CelebrationPreset {
  final String id;
  final String name;
  final CelebrationGroup group;
  final List<PresetEvent> events;
  final List<PresetCategory> categories;
  const CelebrationPreset({
    required this.id,
    required this.name,
    required this.group,
    required this.events,
    required this.categories,
  });
}

const _feastCategories = [
  PresetCategory('Toý mekany'),
  PresetCategory('Naharlar'),
  PresetCategory('Wideo / surat'),
  PresetCategory('Saz / bagşy'),
  PresetCategory('Çadyr'),
  PresetCategory('Ulag'),
  PresetCategory('Beýleki'),
];

const _weddingCategories = [
  PresetCategory('Toý mekany'),
  PresetCategory('Naharlar'),
  PresetCategory('Eşikler'),
  PresetCategory('Saz / bagşy'),
  PresetCategory('Ulag'),
  PresetCategory('Sowgatlar'),
  PresetCategory('Beýleki'),
];

CelebrationPreset _feast(
  String id,
  String name,
  CelebrationGroup group, [
  String? eventName,
]) =>
    CelebrationPreset(
      id: id,
      name: name,
      group: group,
      events: [PresetEvent(eventName ?? name)],
      categories: _feastCategories,
    );

final List<CelebrationPreset> celebrationPresets = [
  const CelebrationPreset(
    id: 'wedding',
    name: 'Toý',
    group: CelebrationGroup.toylar,
    events: [
      PresetEvent('Gudaçylyk', 'joint'),
      PresetEvent('Nika', 'joint'),
      PresetEvent('Gelin toýy', 'bride'),
      PresetEvent('Oglan öýi toýy', 'groom'),
    ],
    categories: _weddingCategories,
  ),
  _feast('sunnet', 'Sünnet toýy', CelebrationGroup.toylar),
  _feast('babek', 'Bäbek toýy', CelebrationGroup.toylar),
  _feast('gulluk', 'Gulluk toýy', CelebrationGroup.toylar),
  _feast('diplom', 'Diplom toýy', CelebrationGroup.toylar),
  _feast('jay', 'Jaý toýy', CelebrationGroup.toylar),
  _feast('sadaka', 'Sadaka', CelebrationGroup.dini),
  _feast('aydylan', 'Aýdylan', CelebrationGroup.dini),
  _feast('agyz-acar', 'Agyz açar', CelebrationGroup.dini),
  _feast('gurbanlyk', 'Gurbanlyk', CelebrationGroup.dini),
  _feast('doglan-gun', 'Doglan gün', CelebrationGroup.beyleki),
  _feast('bos', 'Boş', CelebrationGroup.beyleki, 'Dabara'),
];

CelebrationPreset? presetById(String id) {
  for (final p in celebrationPresets) {
    if (p.id == id) return p;
  }
  return null;
}
