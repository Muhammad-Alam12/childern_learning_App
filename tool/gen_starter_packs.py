#!/usr/bin/env python3
"""One-off generator for the three starter packs. The JSON files are the source of truth."""
import json, math, os

ROOT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'packs')
ZWJ = '\u200d'


def arc(cx, cy, rx, ry, a0, a1, n=14):
    pts = []
    for i in range(n + 1):
        a = math.radians(a0 + (a1 - a0) * i / n)
        pts.append([round(cx + rx * math.cos(a), 3), round(cy - ry * math.sin(a), 3)])
    return pts


# Stroke hints (normalised to the glyph's ink box, y down). Only some letters have them;
# the app falls back to a "start here" dot for the rest.
EN_STROKES = {
    'l': [[[0.5, 0.0], [0.5, 1.0]]],
    'i': [[[0.5, 0.35], [0.5, 1.0]], [[0.5, 0.02], [0.5, 0.06]]],
    't': [[[0.4, 0.0], [0.4, 0.85], [0.75, 1.0]], [[0.05, 0.32], [0.9, 0.32]]],
    'o': [arc(0.5, 0.5, 0.48, 0.48, 60, 420)],
    'c': [arc(0.55, 0.5, 0.45, 0.48, 50, 310)],
    'a': [arc(0.45, 0.62, 0.42, 0.36, 60, 420), [[0.88, 0.25], [0.88, 1.0]]],
    'd': [arc(0.42, 0.68, 0.4, 0.31, 60, 420), [[0.85, 0.0], [0.85, 1.0]]],
    'n': [[[0.12, 0.0], [0.12, 1.0]], [[0.12, 0.3]] + arc(0.5, 0.35, 0.38, 0.3, 160, 0, 8)[1:] + [[0.88, 1.0]]],
    'm': [[[0.08, 0.0], [0.08, 1.0]], [[0.08, 0.3]] + arc(0.29, 0.3, 0.21, 0.28, 160, 0, 6)[1:] + [[0.5, 1.0]],
          [[0.5, 0.3]] + arc(0.71, 0.3, 0.21, 0.28, 160, 0, 6)[1:] + [[0.92, 1.0]]],
    'h': [[[0.12, 0.0], [0.12, 1.0]], [[0.12, 0.6]] + arc(0.5, 0.62, 0.38, 0.25, 160, 0, 8)[1:] + [[0.88, 1.0]]],
    'p': [[[0.12, 0.0], [0.12, 1.0]], arc(0.5, 0.32, 0.38, 0.3, 160, -200)],
    's': [arc(0.5, 0.25, 0.38, 0.24, 30, 270, 8) + arc(0.5, 0.74, 0.4, 0.25, 90, -150, 8)[1:]],
    'e': [[[0.08, 0.5], [0.92, 0.5]] + arc(0.5, 0.5, 0.42, 0.48, 0, 310, 12)[1:]],
}

EN_LETTERS = [
    # teaching order (synthetic phonics): s a t p i n m d g o c k e u r h b f l j v w x y z q
    ('s', 'ess', '/s/', 'sss', 'sun', '☀️'), ('a', 'ay', '/a/', 'ah', 'ant', '🐜'),
    ('t', 'tee', '/t/', 'tuh', 'tiger', '🐯'), ('p', 'pee', '/p/', 'puh', 'pig', '🐷'),
    ('i', 'eye', '/i/', 'ih', 'insect', '🐞'), ('n', 'en', '/n/', 'nnn', 'nest', '🪺'),
    ('m', 'em', '/m/', 'mmm', 'moon', '🌙'), ('d', 'dee', '/d/', 'duh', 'dog', '🐶'),
    ('g', 'gee', '/g/', 'guh', 'goat', '🐐'), ('o', 'oh', '/o/', 'o', 'octopus', '🐙'),
    ('c', 'see', '/k/', 'kuh', 'cat', '🐱'), ('k', 'kay', '/k/', 'kuh', 'kite', '🪁'),
    ('e', 'ee', '/e/', 'eh', 'egg', '🥚'), ('u', 'you', '/u/', 'uh', 'umbrella', '☂️'),
    ('r', 'ar', '/r/', 'rrr', 'rabbit', '🐰'), ('h', 'aitch', '/h/', 'huh', 'hat', '🎩'),
    ('b', 'bee', '/b/', 'buh', 'ball', '⚽'), ('f', 'ef', '/f/', 'fff', 'fish', '🐟'),
    ('l', 'el', '/l/', 'lll', 'lion', '🦁'), ('j', 'jay', '/j/', 'juh', 'jam', '🍯'),
    ('v', 'vee', '/v/', 'vvv', 'van', '🚐'), ('w', 'double you', '/w/', 'wuh', 'whale', '🐳'),
    ('x', 'ex', '/ks/', 'ks', 'fox', '🦊'), ('y', 'why', '/y/', 'yuh', 'yo-yo', '🪀'),
    ('z', 'zee', '/z/', 'zzz', 'zero', '0️⃣'), ('q', 'cue', '/kw/', 'kwuh', 'queen', '👑'),
]
# 'n' example: nest emoji is new-ish; use a safer one
EN_LETTERS[5] = ('n', 'en', '/n/', 'nnn', 'nose', '👃')
EN_LETTERS[11] = ('k', 'kay', '/k/', 'kuh', 'key', '🔑')
EN_LETTERS[23] = ('y', 'why', '/y/', 'yuh', 'yak', '🐂')

EN_WORDS = [
    ('nap', '😴'), ('pin', '📌'), ('tap', '🚰'), ('ant', '🐜'), ('map', '🗺️'), ('pan', '🍳'),
    ('dog', '🐶'), ('cat', '🐱'), ('pig', '🐷'), ('sun', '☀️'), ('hat', '🎩'), ('bed', '🛏️'),
    ('cup', '☕'), ('hen', '🐔'), ('box', '📦'), ('pen', '🖊️'), ('bat', '🦇'), ('jam', '🍯'),
    ('web', '🕸️'), ('van', '🚐'), ('lip', '👄'), ('net', '🥅'), ('bus', '🚌'), ('fox', '🦊'),
    ('egg', '🥚'), ('bug', '🐛'), ('nut', '🥜'), ('jet', '✈️'),
]
EN_SIGHT = ['the', 'a', 'is', 'on', 'in', 'to', 'and', 'so', 'go', 'up', 'said', 'was', 'his', 'has', 'he', 'it']
EN_SENTENCES = [
    ('A cat sat.', '🐱'), ('The dog is on a mat.', '🐶'), ('A pig is in the mud.', '🐷'),
    ('The sun is up.', '☀️'), ('A hen and a fox.', '🐔'), ('A bug is on a lip.', '🐛'),
    ('The fox has a box.', '🦊'), ('Dad has a red cap.', '👒'),
]
EN_STORIES = [
    {'id': 'pip-the-pup', 'title': 'Pip the Pup', 'cover': '🐶', 'pages': [
        ('Pip is a pup.', '🐶'), ('Pip has a red cap.', '👒'), ('Pip runs to a big log.', '🌲'),
        ('A cat sits on the log.', '🐱'), ('Pip and the cat nap in the sun.', '☀️'), ('Pip is glad.', '😊')],
     'question': ('Who sits on the log?', [('🐱', 'cat'), ('🐷', 'pig'), ('🐔', 'hen')], 0)},
    {'id': 'sam-and-the-bug', 'title': 'Sam and the Bug', 'cover': '🐛', 'pages': [
        ('Sam has a net.', '🥅'), ('A big bug sits on a twig.', '🐛'), ('Sam gets his net.', '👦'),
        ('The bug hops up and off!', '🐛'), ('Sam lets the bug go.', '👋'), ('The bug is glad and so is Sam.', '😊')],
     'question': ('What does Sam have?', [('🥅', 'net'), ('🎩', 'hat'), ('📦', 'box')], 0)},
    {'id': 'max-in-a-box', 'title': 'Max in a Box', 'cover': '🦊', 'pages': [
        ('Max the fox has a big box.', '📦'), ('Max hops in the box.', '🦊'), ('The box tips and rolls!', '🌀'),
        ('Max lands in the mud.', '💦'), ('Max sits up and grins.', '😁'), ('"Let us go again!" said Max.', '🎉')],
     'question': ('Where does Max land?', [('💦', 'mud'), ('🛏️', 'bed'), ('🚌', 'bus')], 0)},
]

# ---------------------------------------------------------------- Arabic
AR_NONJOIN = set('ادذرزو')
AR_LETTERS = [
    ('alif', 'ا', 'ألف', 'أَ', 'أرنب', '🐰'), ('ba', 'ب', 'باء', 'بَ', 'بطة', '🦆'),
    ('ta', 'ت', 'تاء', 'تَ', 'تمر', '🌴'), ('tha', 'ث', 'ثاء', 'ثَ', 'ثعلب', '🦊'),
    ('jim', 'ج', 'جيم', 'جَ', 'جمل', '🐫'), ('ha', 'ح', 'حاء', 'حَ', 'حصان', '🐴'),
    ('kha', 'خ', 'خاء', 'خَ', 'خروف', '🐑'), ('dal', 'د', 'دال', 'دَ', 'دب', '🐻'),
    ('dhal', 'ذ', 'ذال', 'ذَ', 'ذرة', '🌽'), ('ra', 'ر', 'راء', 'رَ', 'رجل', '👨'),
    ('zay', 'ز', 'زاي', 'زَ', 'زهرة', '🌼'), ('sin', 'س', 'سين', 'سَ', 'سمكة', '🐟'),
    ('shin', 'ش', 'شين', 'شَ', 'شمس', '☀️'), ('sad', 'ص', 'صاد', 'صَ', 'صقر', '🦅'),
    ('dad', 'ض', 'ضاد', 'ضَ', 'ضفدع', '🐸'), ('taa', 'ط', 'طاء', 'طَ', 'طائرة', '✈️'),
    ('zaa', 'ظ', 'ظاء', 'ظَ', 'ظرف', '✉️'), ('ain', 'ع', 'عين', 'عَ', 'عنب', '🍇'),
    ('ghain', 'غ', 'غين', 'غَ', 'غيمة', '☁️'), ('fa', 'ف', 'فاء', 'فَ', 'فيل', '🐘'),
    ('qaf', 'ق', 'قاف', 'قَ', 'قمر', '🌙'), ('kaf', 'ك', 'كاف', 'كَ', 'كلب', '🐕'),
    ('lam', 'ل', 'لام', 'لَ', 'ليمون', '🍋'), ('mim', 'م', 'ميم', 'مَ', 'موز', '🍌'),
    ('nun', 'ن', 'نون', 'نَ', 'نحلة', '🐝'), ('haa', 'ه', 'هاء', 'هَ', 'هدية', '🎁'),
    ('waw', 'و', 'واو', 'وَ', 'وردة', '🌹'), ('ya', 'ي', 'ياء', 'يَ', 'يد', '✋'),
]
AR_WORDS = [
    ('باب', '🚪'), ('بيت', '🏠'), ('قلم', '✏️'), ('كلب', '🐕'), ('قط', '🐈'), ('شمس', '☀️'),
    ('قمر', '🌙'), ('نمر', '🐅'), ('فيل', '🐘'), ('سمك', '🐟'), ('بحر', '🌊'), ('ورد', '🌹'),
    ('موز', '🍌'), ('لبن', '🥛'), ('خبز', '🍞'), ('عين', '👁️'), ('يد', '✋'), ('دب', '🐻'),
    ('جمل', '🐫'), ('ثلج', '❄️'), ('نحل', '🐝'), ('حوت', '🐋'), ('طبل', '🥁'), ('كتاب', '📖'),
    ('ديك', '🐓'), ('ولد', '👦'), ('بنت', '👧'), ('عنب', '🍇'),
]
AR_SENTENCES = [
    ('هذا بيت.', '🏠'), ('القط صغير.', '🐈'), ('الشمس في السماء.', '☀️'), ('الولد يأكل الموز.', '🍌'),
    ('البنت تقرأ كتابا.', '📖'), ('السمك في البحر.', '🐟'), ('الفيل كبير.', '🐘'), ('الديك يصيح.', '🐓'),
]
AR_STORIES = [
    {'id': 'susu-the-cat', 'title': 'القطة سوسو', 'cover': '🐈', 'pages': [
        ('سوسو قطة صغيرة.', '🐈'), ('تحب سوسو الحليب كثيرا.', '🥛'), ('في الصباح تلعب سوسو بالكرة.', '⚽'),
        ('تتدحرج الكرة تحت الكرسي.', '🛋️'), ('تجد سوسو الكرة وتفرح.', '😺'), ('ثم تنام سوسو في الشمس.', '☀️')],
     'question': ('ماذا تحب سوسو؟', [('🥛', 'الحليب'), ('🍌', 'الموز'), ('🍞', 'الخبز')], 0)},
    {'id': 'apple-tree', 'title': 'شجرة التفاح', 'cover': '🌳', 'pages': [
        ('في الحديقة شجرة تفاح كبيرة.', '🌳'), ('جاء عصفور وجلس على الغصن.', '🐦'),
        ('أكل العصفور من التفاح الأحمر.', '🍎'), ('ثم غنى العصفور أغنية جميلة.', '🎶'),
        ('ضحك الأطفال وصفقوا.', '👏'), ('قال العصفور: شكرا يا شجرة!', '💚')],
     'question': ('من جلس على الغصن؟', [('🐦', 'عصفور'), ('🐈', 'قطة'), ('🐟', 'سمكة')], 0)},
    {'id': 'nunu-the-fish', 'title': 'نونو في البحر', 'cover': '🐟', 'pages': [
        ('في البحر سمكة زرقاء صغيرة.', '🐟'), ('اسمها نونو.', '💙'), ('تسبح نونو بين الصخور الملونة.', '🐠'),
        ('رأت نونو حوتا كبيرا.', '🐋'), ('قال الحوت: لا تخافي، أنا صديقك.', '🤝'),
        ('سبحت نونو والحوت معا حتى المساء.', '🌅')],
     'question': ('من رأت نونو؟', [('🐋', 'حوت'), ('🐘', 'فيل'), ('🐫', 'جمل')], 0)},
]

# ---------------------------------------------------------------- Urdu
UR_NONJOIN = set('ادڈذرڑزژوےء')
UR_LETTERS = [
    ('alif', 'ا', 'الف', 'اَ', 'انگور', '🍇'), ('be', 'ب', 'بے', 'بَ', 'بلی', '🐱'),
    ('pe', 'پ', 'پے', 'پَ', 'پانی', '💧'), ('te', 'ت', 'تے', 'تَ', 'تتلی', '🦋'),
    ('tte', 'ٹ', 'ٹے', 'ٹَ', 'ٹماٹر', '🍅'), ('se', 'ث', 'ثے', 'ثَ', 'ثمر', '🍒'),
    ('jim', 'ج', 'جیم', 'جَ', 'جہاز', '✈️'), ('che', 'چ', 'چے', 'چَ', 'چاند', '🌙'),
    ('bari-he', 'ح', 'بڑی حے', 'حَ', 'حلوہ', '🍮'), ('khe', 'خ', 'خے', 'خَ', 'خرگوش', '🐰'),
    ('dal', 'د', 'دال', 'دَ', 'دودھ', '🥛'), ('ddal', 'ڈ', 'ڈال', 'ڈَ', 'ڈبہ', '📦'),
    ('zal', 'ذ', 'ذال', 'ذَ', 'ذائقہ', '👅'), ('re', 'ر', 'رے', 'رَ', 'ریل', '🚂'),
    ('rre', 'ڑ', 'ڑے', 'ڑ', 'پہاڑ', '⛰️'), ('ze', 'ز', 'زے', 'زَ', 'زمین', '🌍'),
    ('zhe', 'ژ', 'ژے', 'ژَ', 'ژالہ', '🌨️'), ('sin', 'س', 'سین', 'سَ', 'سیب', '🍎'),
    ('shin', 'ش', 'شین', 'شَ', 'شیر', '🦁'), ('swad', 'ص', 'صاد', 'صَ', 'صبح', '🌅'),
    ('zwad', 'ض', 'ضاد', 'ضَ', 'ضرب', '✖️'), ('toe', 'ط', 'طوئے', 'طَ', 'طبلہ', '🥁'),
    ('zoe', 'ظ', 'ظوئے', 'ظَ', 'ظرف', '✉️'), ('ain', 'ع', 'عین', 'عَ', 'عینک', '👓'),
    ('ghain', 'غ', 'غین', 'غَ', 'غبارہ', '🎈'), ('fe', 'ف', 'فے', 'فَ', 'فوارہ', '⛲'),
    ('qaf', 'ق', 'قاف', 'قَ', 'قلم', '🖊️'), ('kaf', 'ک', 'کاف', 'کَ', 'کتا', '🐕'),
    ('gaf', 'گ', 'گاف', 'گَ', 'گائے', '🐄'), ('lam', 'ل', 'لام', 'لَ', 'لڑکا', '👦'),
    ('mim', 'م', 'میم', 'مَ', 'مچھلی', '🐟'), ('nun', 'ن', 'نون', 'نَ', 'ناک', '👃'),
    ('wao', 'و', 'واؤ', 'وَ', 'وقت', '⏰'), ('choti-he', 'ہ', 'چھوٹی ہے', 'ہَ', 'ہاتھی', '🐘'),
    ('do-chashmi-he', 'ھ', 'دو چشمی ہے', 'بھ', 'بھالو', '🐻'), ('hamza', 'ء', 'ہمزہ', 'ء', 'دائرہ', '⭕'),
    ('choti-ye', 'ی', 'چھوٹی یے', 'یَ', 'چابی', '🔑'), ('bari-ye', 'ے', 'بڑی یے', 'ے', 'پتے', '🍃'),
]
UR_WORDS = [
    ('بلی', '🐱'), ('گھر', '🏠'), ('کتا', '🐕'), ('سیب', '🍎'), ('چاند', '🌙'), ('پانی', '💧'),
    ('دودھ', '🥛'), ('سانپ', '🐍'), ('شیر', '🦁'), ('ناک', '👃'), ('کان', '👂'), ('ہاتھ', '✋'),
    ('کیلا', '🍌'), ('انڈا', '🥚'), ('مچھلی', '🐟'), ('بکری', '🐐'), ('گاڑی', '🚗'), ('کتاب', '📖'),
    ('پھول', '🌸'), ('درخت', '🌳'), ('بادل', '☁️'), ('سورج', '☀️'), ('چڑیا', '🐦'), ('تارا', '⭐'),
    ('گیند', '⚽'), ('ٹوپی', '👒'), ('جوتا', '👟'), ('اونٹ', '🐪'),
]
UR_SENTENCES = [
    ('یہ بلی ہے۔', '🐱'), ('چاند چمک رہا ہے۔', '🌙'), ('علی کے پاس گیند ہے۔', '⚽'), ('پھول بہت پیارا ہے۔', '🌸'),
    ('مچھلی پانی میں ہے۔', '🐟'), ('سورج نکل آیا۔', '☀️'), ('بکری گھاس کھاتی ہے۔', '🐐'), ('یہ میری کتاب ہے۔', '📖'),
]
UR_STORIES = [
    {'id': 'mina-the-sparrow', 'title': 'ننھی چڑیا', 'cover': '🐦', 'pages': [
        ('ایک ننھی چڑیا تھی۔', '🐦'), ('چڑیا کا نام مینا تھا۔', '💛'), ('مینا روز صبح گانا گاتی تھی۔', '🎶'),
        ('ایک دن بادل آئے اور بارش ہوئی۔', '🌧️'), ('مینا نے پتوں کے نیچے آرام کیا۔', '🍃'),
        ('دھوپ نکلی تو مینا پھر خوشی سے گانے لگی۔', '☀️')],
     'question': ('بارش میں مینا کہاں گئی؟', [('🍃', 'پتوں کے نیچے'), ('🏠', 'گھر میں'), ('🚗', 'گاڑی میں')], 0)},
    {'id': 'alis-ball', 'title': 'علی کی گیند', 'cover': '⚽', 'pages': [
        ('علی کے پاس ایک لال گیند ہے۔', '⚽'), ('علی باغ میں گیند سے کھیلتا ہے۔', '🌳'),
        ('گیند اچھل کر جھاڑی میں چلی گئی۔', '🌿'), ('ایک بلی نے گیند ڈھونڈ لی۔', '🐱'),
        ('علی نے بلی کا شکریہ ادا کیا۔', '😊'), ('اب دونوں مل کر کھیلتے ہیں۔', '🎉')],
     'question': ('گیند کس نے ڈھونڈی؟', [('🐱', 'بلی'), ('🐕', 'کتا'), ('🐦', 'چڑیا')], 0)},
    {'id': 'moon-and-stars', 'title': 'چاند اور تارے', 'cover': '🌙', 'pages': [
        ('رات کو آسمان پر چاند نکلا۔', '🌙'), ('چاند کے ساتھ بہت سے تارے تھے۔', '✨'),
        ('ایک چھوٹا تارا بہت شرمیلا تھا۔', '⭐'), ('چاند نے کہا، تم بھی چمکو!', '🌙'),
        ('چھوٹا تارا مسکرایا اور چمکنے لگا۔', '🌟'), ('سارا آسمان روشن ہو گیا۔', '🌌')],
     'question': ('شرمیلا کون تھا؟', [('⭐', 'چھوٹا تارا'), ('🌙', 'چاند'), ('☀️', 'سورج')], 0)},
]


TATWEEL = '\u0640'


def forms(glyph, nonjoin):
    # Tatweel (kashida) makes the joining stroke visible, as in printed primers.
    if nonjoin:
        return {'isolated': glyph, 'initial': glyph, 'medial': TATWEEL + glyph, 'final': TATWEEL + glyph}
    return {'isolated': glyph, 'initial': glyph + TATWEEL, 'medial': TATWEEL + glyph + TATWEEL, 'final': TATWEEL + glyph}


def split_word(text, letters):
    by_glyph = {l['glyph']: l['id'] for l in letters}
    out = []
    for ch in text:
        if ch not in by_glyph:
            raise SystemExit(f'word {text!r}: no letter for {ch!r}')
        out.append(by_glyph[ch])
    return out


def stories(src):
    out = []
    for s in src:
        q = s['question']
        out.append({'id': s['id'], 'title': s['title'], 'cover': s['cover'],
                    'pages': [{'text': t, 'picture': p} for t, p in s['pages']],
                    'question': {'prompt': q[0], 'options': [{'picture': p, 'label': l} for p, l in q[1]], 'answer': q[2]}})
    return out


def build_en():
    letters = []
    for gid, name, sound, speak, word, pic in EN_LETTERS:
        l = {'id': gid, 'glyph': gid, 'upper': gid.upper(), 'name': name, 'sound': sound, 'soundSpeak': speak,
             'exampleWord': word, 'picture': pic}
        if gid in EN_STROKES:
            l['strokes'] = EN_STROKES[gid]
        letters.append(l)
    words = [{'id': t, 'text': t, 'picture': p, 'letters': split_word(t, letters)} for t, p in EN_WORDS]
    return {'schemaVersion': 1, 'id': 'en', 'name': 'English', 'nativeName': 'English', 'direction': 'ltr',
            'ttsLocale': 'en-US', 'fontFamily': 'Andika', 'hasLetterForms': False, 'unitSize': 4,
            'sightWords': EN_SIGHT, 'letters': letters, 'words': words,
            'sentences': [{'id': f's{i+1}', 'text': t, 'picture': p} for i, (t, p) in enumerate(EN_SENTENCES)],
            'stories': stories(EN_STORIES)}


def build_rtl(code, name, native, tts, font, src_letters, nonjoin, src_words, sents, strs, sight):
    letters = []
    for gid, glyph, lname, speak, word, pic in src_letters:
        letters.append({'id': gid, 'glyph': glyph, 'name': lname, 'sound': speak, 'soundSpeak': speak,
                        'exampleWord': word, 'picture': pic, 'joins': glyph not in nonjoin,
                        'forms': forms(glyph, glyph in nonjoin)})
    words = [{'id': f'w{i+1}', 'text': t, 'picture': p, 'letters': split_word(t, letters)}
             for i, (t, p) in enumerate(src_words)]
    return {'schemaVersion': 1, 'id': code, 'name': name, 'nativeName': native, 'direction': 'rtl',
            'ttsLocale': tts, 'fontFamily': font, 'hasLetterForms': True, 'unitSize': 4,
            'sightWords': sight, 'letters': letters, 'words': words,
            'sentences': [{'id': f's{i+1}', 'text': t, 'picture': p} for i, (t, p) in enumerate(sents)],
            'stories': stories(strs)}


def main():
    packs = {
        'en': build_en(),
        'ur': build_rtl('ur', 'Urdu', 'اردو', 'ur-PK', 'NotoNastaliqUrdu', UR_LETTERS, UR_NONJOIN, UR_WORDS,
                        UR_SENTENCES, UR_STORIES, ['ہے', 'یہ', 'کے', 'کا', 'کی', 'میں', 'سے', 'پاس', 'نے', 'تھا', 'تھی']),
        'ar': build_rtl('ar', 'Arabic', 'العربية', 'ar-SA', 'NotoNaskhArabic', AR_LETTERS, AR_NONJOIN, AR_WORDS,
                        AR_SENTENCES, AR_STORIES, ['في', 'هذا', 'على', 'من', 'ثم', 'يا', 'أنا', 'قال']),
    }
    for code, pack in packs.items():
        d = os.path.join(ROOT, code)
        os.makedirs(os.path.join(d, 'audio'), exist_ok=True)
        with open(os.path.join(d, 'pack.json'), 'w', encoding='utf-8') as f:
            json.dump(pack, f, ensure_ascii=False, indent=1)
            f.write('\n')
        with open(os.path.join(d, 'audio', 'README.txt'), 'w') as f:
            f.write('Drop recorded clips here as <id>.mp3 to replace text-to-speech.\n'
                    'Ids: letter-<letterId>-name, letter-<letterId>-sound, word-<wordId>, sentence-<id>,\n'
                    'story-<storyId>-<pageIndex>, story-<storyId>-title. See CONTENT_GUIDE.md.\n')
        print(code, len(pack['letters']), 'letters', len(pack['words']), 'words')
    with open(os.path.join(ROOT, 'index.json'), 'w') as f:
        json.dump({'packs': list(packs.keys())}, f, indent=1)
        f.write('\n')


main()
