import '../content/pack.dart';

enum NodeType { sounds, letters, forms, blend, words, sentences, story, review }

/// One stop on the home map.
class PathNode {
  const PathNode({
    required this.id,
    required this.type,
    required this.unit,
    this.letterIds = const [],
    this.wordIds = const [],
    this.sentenceIds = const [],
    this.storyId,
  });

  final String id;
  final NodeType type;
  final int unit;
  final List<String> letterIds;
  final List<String> wordIds;
  final List<String> sentenceIds;
  final String? storyId;
}

/// The learning path for one language, built entirely from its pack.
///
/// Letters are taught in pack order, [Pack.unitSize] at a time. Each unit has:
/// Sounds -> Letters -> Letter forms (if the script has them) -> Blending ->
/// Words, with Sentences, Stories and spaced Review stops placed as the child's
/// known letters grow. Blending and Words pick the most decodable words for the
/// letters known so far, so practice text matches what has been taught.
class Curriculum {
  Curriculum._(this.pack, this.nodes, this.units);

  final Pack pack;
  final List<PathNode> nodes;

  /// Letter ids per unit.
  final List<List<String>> units;

  static const passMark = 0.8;
  static const wordsPerNode = 4;
  static const sentencesPerNode = 2;

  factory Curriculum.build(Pack pack) {
    final units = <List<String>>[];
    for (var i = 0; i < pack.letters.length; i += pack.unitSize) {
      final end = (i + pack.unitSize).clamp(0, pack.letters.length);
      units.add(pack.letters.sublist(i, end).map((l) => l.id).toList());
    }

    final storyUnits = <int, String>{};
    final nStories = pack.stories.length;
    for (var k = 0; k < nStories; k++) {
      var u = ((k + 1) * units.length / (nStories + 1)).round();
      if (k == nStories - 1) u = units.length - 1;
      u = u.clamp(1, units.length - 1);
      while (storyUnits.containsKey(u) && u < units.length - 1) {
        u++;
      }
      storyUnits[u] = pack.stories[k].id;
    }

    final nodes = <PathNode>[];
    final known = <String>{};
    final wordUses = <String, int>{};
    var nextSentence = 0;

    for (var u = 0; u < units.length; u++) {
      final letters = units[u];
      known.addAll(letters);
      nodes.add(PathNode(id: 'u$u-sounds', type: NodeType.sounds, unit: u, letterIds: letters));
      nodes.add(PathNode(id: 'u$u-letters', type: NodeType.letters, unit: u, letterIds: letters));
      if (pack.hasLetterForms) {
        nodes.add(PathNode(id: 'u$u-forms', type: NodeType.forms, unit: u, letterIds: letters));
      }
      if (u >= 1 || units.length == 1) {
        final words = pickWords(pack, known, wordUses, wordsPerNode);
        for (final w in words) {
          wordUses[w] = (wordUses[w] ?? 0) + 1;
        }
        nodes.add(PathNode(id: 'u$u-blend', type: NodeType.blend, unit: u, letterIds: letters, wordIds: words));
        nodes.add(PathNode(id: 'u$u-words', type: NodeType.words, unit: u, letterIds: letters, wordIds: words));
      }
      if (u >= 2 && u.isEven && pack.sentences.isNotEmpty) {
        final ids = <String>[];
        for (var k = 0; k < sentencesPerNode; k++) {
          ids.add(pack.sentences[nextSentence % pack.sentences.length].id);
          nextSentence++;
        }
        nodes.add(PathNode(id: 'u$u-sentences', type: NodeType.sentences, unit: u, sentenceIds: ids));
      }
      if (storyUnits.containsKey(u)) {
        nodes.add(PathNode(id: 'u$u-story', type: NodeType.story, unit: u, storyId: storyUnits[u]));
      }
      if (u >= 1 && u.isOdd) {
        nodes.add(PathNode(id: 'u$u-review', type: NodeType.review, unit: u, letterIds: known.toList()));
      }
    }
    return Curriculum._(pack, nodes, units);
  }

  /// Share of a word's letters the child already knows (0..1).
  static double decodability(Word w, Set<String> known) =>
      w.letters.isEmpty ? 0 : w.letters.where(known.contains).length / w.letters.length;

  /// The most decodable words, preferring ones used least so far.
  static List<String> pickWords(Pack pack, Set<String> known, Map<String, int> uses, int count) {
    final ranked = [...pack.words]
      ..sort((a, b) {
        final d = decodability(b, known).compareTo(decodability(a, known));
        if (d != 0) return d;
        final u = (uses[a.id] ?? 0).compareTo(uses[b.id] ?? 0);
        if (u != 0) return u;
        return pack.words.indexOf(a).compareTo(pack.words.indexOf(b));
      });
    return ranked.take(count).map((w) => w.id).toList();
  }

  int indexOf(String nodeId) => nodes.indexWhere((n) => n.id == nodeId);

  PathNode? node(String id) {
    final i = indexOf(id);
    return i < 0 ? null : nodes[i];
  }

  bool isComplete(String nodeId, Map<String, double> scores) => (scores[nodeId] ?? 0) >= passMark;

  /// The first stop not yet passed (or the last one when everything is done).
  int currentIndex(Map<String, double> scores) {
    for (var i = 0; i < nodes.length; i++) {
      if (!isComplete(nodes[i].id, scores)) return i;
    }
    return nodes.length - 1;
  }

  /// A stop is open when it is passed already or is the current one.
  bool isUnlocked(int index, Map<String, double> scores) => index <= currentIndex(scores);

  /// Letters taught in units before [unit].
  List<String> lettersBefore(int unit) => [for (var u = 0; u < unit && u < units.length; u++) ...units[u]];

  int completedCount(Map<String, double> scores) => nodes.where((n) => isComplete(n.id, scores)).length;
}
