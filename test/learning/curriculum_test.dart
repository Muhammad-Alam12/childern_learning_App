import 'package:flutter_test/flutter_test.dart';
import 'package:harf/content/pack.dart';
import 'package:harf/learning/curriculum.dart';

import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Map<String, Pack> packs;
  setUpAll(() async => packs = await loadPacks());

  test('path starts with Sounds then Letters for the first letters', () {
    final c = Curriculum.build(packs['en']!);
    expect(c.nodes.first.type, NodeType.sounds);
    expect(c.nodes[1].type, NodeType.letters);
    expect(c.nodes.first.letterIds, ['s', 'a', 't', 'p']);
  });

  test('every language gets every stage; Letter forms only for Urdu and Arabic', () {
    for (final code in ['en', 'ur', 'ar']) {
      final c = Curriculum.build(packs[code]!);
      final types = c.nodes.map((n) => n.type).toSet();
      expect(
        types,
        containsAll([
          NodeType.sounds,
          NodeType.letters,
          NodeType.blend,
          NodeType.words,
          NodeType.sentences,
          NodeType.story,
          NodeType.review,
        ]),
        reason: code,
      );
      expect(types.contains(NodeType.forms), code != 'en', reason: code);
      expect(c.nodes.where((n) => n.type == NodeType.story), hasLength(3), reason: code);
      expect(c.units.expand((u) => u).toList(), packs[code]!.letters.map((l) => l.id).toList());
      expect(c.nodes.map((n) => n.id).toSet(), hasLength(c.nodes.length), reason: 'ids unique');
    }
  });

  test('stories come after the first unit and in pack order', () {
    final c = Curriculum.build(packs['ar']!);
    final stories = c.nodes.where((n) => n.type == NodeType.story).toList();
    expect(stories.map((n) => n.storyId), packs['ar']!.stories.map((s) => s.id));
    expect(stories.first.unit, greaterThanOrEqualTo(1));
  });

  test('blending picks the most decodable words for letters known so far', () {
    final p = packs['en']!;
    final c = Curriculum.build(p);
    final blend = c.nodes.firstWhere((n) => n.type == NodeType.blend);
    final known = c.lettersBefore(blend.unit + 1).toSet();
    final picked = blend.wordIds.map(p.word).toList();
    final best = p.words.map((w) => Curriculum.decodability(w, known)).reduce((a, b) => a > b ? a : b);
    expect(Curriculum.decodability(picked.first, known), best);
    expect(picked.where((w) => Curriculum.decodability(w, known) == 1.0), isNotEmpty);
  });

  test('unlocking: only passed stops and the current one are open', () {
    final c = Curriculum.build(packs['en']!);
    final scores = <String, double>{};
    expect(c.currentIndex(scores), 0);
    expect(c.isUnlocked(0, scores), isTrue);
    expect(c.isUnlocked(1, scores), isFalse);
    scores[c.nodes[0].id] = 0.7; // below the pass mark
    expect(c.currentIndex(scores), 0);
    scores[c.nodes[0].id] = 0.8;
    expect(c.currentIndex(scores), 1);
    expect(c.isUnlocked(1, scores), isTrue);
    expect(c.completedCount(scores), 1);
  });

  test('decodability is the share of known letters', () {
    const w = Word(id: 'w', text: 'cat', picture: '🐱', letters: ['c', 'a', 't']);
    expect(Curriculum.decodability(w, {'a', 't'}), closeTo(2 / 3, 1e-9));
    expect(Curriculum.decodability(w, {}), 0);
  });
}
