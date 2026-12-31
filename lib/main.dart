import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
 
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final p = await SharedPreferences.getInstance();
    stars.value = p.getInt('stars') ?? 0;
    soundOn.value = p.getBool('sound') ?? true;
    speechRate.value = p.getDouble('rate') ?? 0.38;
    childName.value = p.getString('name') ?? '';
  } catch (_) {}
  runApp(const App());
}
 
// ===================== الصوت والحفظ =====================
final FlutterTts _tts = FlutterTts();
Future<void>? _ttsInit;
 
// تجهيز الصوت: اختيار أفضل صوت عربي متوفر في التلفون
Future<void> _setupTts() async {
  try {
    final engines = await _tts.getEngines;
    if (engines is List && engines.contains('com.google.android.tts')) {
      await _tts.setEngine('com.google.android.tts');
    }
  } catch (_) {}
  try {
    await _tts.setLanguage('ar-SA');
  } catch (_) {
    try {
      await _tts.setLanguage('ar');
    } catch (_) {}
  }
  try {
    final voices = await _tts.getVoices;
    if (voices is List) {
      final ar = voices
          .whereType<Map>()
          .where((v) => '${v['locale']}'.toLowerCase().startsWith('ar'))
          .toList();
      if (ar.isNotEmpty) {
        // نفضّل الأصوات عالية الجودة (network)
        ar.sort((a, b) {
          int score(Map v) {
            final n = '${v['name']}'.toLowerCase();
            var sc = 0;
            if (n.contains('network')) sc += 2;
            if (!n.contains('local')) sc += 1;
            return sc;
          }
 
          return score(b).compareTo(score(a));
        });
        final v = ar.first;
        await _tts.setVoice(
            {'name': '${v['name']}', 'locale': '${v['locale']}'});
      }
    }
  } catch (_) {}
  try {
    await _tts.setSpeechRate(speechRate.value);
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
  } catch (_) {}
}
 
Future<void> say(String text) async {
  try {
    if (!soundOn.value) return;
    _ttsInit ??= _setupTts();
    await _ttsInit;
    await _tts.stop();
    await _tts.speak(text);
  } catch (_) {}
}
 
void stopSay() {
  try {
    _tts.stop();
  } catch (_) {}
}
 
final stars = ValueNotifier<int>(0);
final soundOn = ValueNotifier<bool>(true);
final speechRate = ValueNotifier<double>(0.38);
final childName = ValueNotifier<String>('');
 
String greetName() =>
    childName.value.trim().isEmpty ? 'بَطَل' : childName.value.trim();
 
Item letterOfDay() => letterItems[
    DateTime.now().difference(DateTime(2026)).inDays.abs() % letterItems.length];
 
Future<void> saveSettings() async {
  try {
    final p = await SharedPreferences.getInstance();
    await p.setBool('sound', soundOn.value);
    await p.setDouble('rate', speechRate.value);
    await p.setString('name', childName.value);
  } catch (_) {}
}
 
Future<void> addStar() async {
  stars.value++;
  try {
    final p = await SharedPreferences.getInstance();
    await p.setInt('stars', stars.value);
  } catch (_) {}
}
 
// ===================== البيانات =====================
class Item {
  final String sym, word, pic, say, ask;
  final Color? color;
  const Item(this.sym, this.word, this.pic, this.say, this.ask, [this.color]);
}
 
// النطق بالتشكيل (الفصحى): اسم الحرف + الكلمة
const _lt = <String, List<String>>{
  'أ': ['أَلِف', 'أَرْنَب'],
  'ب': ['بَاء', 'بَطَّة'],
  'ت': ['تَاء', 'تُفَّاحَة'],
  'ث': ['ثَاء', 'ثَعْلَب'],
  'ج': ['جِيم', 'جَمَل'],
  'ح': ['حَاء', 'حِصَان'],
  'خ': ['خَاء', 'خَرُوف'],
  'د': ['دَال', 'دَجَاجَة'],
  'ذ': ['ذَال', 'ذُرَة'],
  'ر': ['رَاء', 'رُوبُوت'],
  'ز': ['زَاي', 'زَرَافَة'],
  'س': ['سِين', 'سَمَكَة'],
  'ش': ['شِين', 'شَمْس'],
  'ص': ['صَاد', 'صَارُوخ'],
  'ض': ['ضَاد', 'ضِفْدَع'],
  'ط': ['طَاء', 'طَائِرَة'],
  'ظ': ['ظَاء', 'ظَرْف'],
  'ع': ['عَيْن', 'عِنَب'],
  'غ': ['غَيْن', 'غَزَال'],
  'ف': ['فَاء', 'فِيل'],
  'ق': ['قَاف', 'قَمَر'],
  'ك': ['كَاف', 'كَلْب'],
  'ل': ['لَام', 'لَيْمُون'],
  'م': ['مِيم', 'مَوْز'],
  'ن': ['نُون', 'نَحْلَة'],
  'ه': ['هَاء', 'هَدِيَّة'],
  'و': ['وَاو', 'وَرْدَة'],
  'ي': ['يَاء', 'يَد'],
};
 
Item letter(String l, String name, String word, String pic) {
  final t = _lt[l]!;
  return Item(l, word, pic, '${t[0]}، ${t[1]}',
      'أَيْنَ صُورَةُ حَرْفِ ${t[0]}؟');
}
 
final letterItems = <Item>[
  letter('أ', 'ألف', 'أرنب', '🐰'),
  letter('ب', 'باء', 'بطة', '🦆'),
  letter('ت', 'تاء', 'تفاحة', '🍎'),
  letter('ث', 'ثاء', 'ثعلب', '🦊'),
  letter('ج', 'جيم', 'جمل', '🐫'),
  letter('ح', 'حاء', 'حصان', '🐴'),
  letter('خ', 'خاء', 'خروف', '🐑'),
  letter('د', 'دال', 'دجاجة', '🐔'),
  letter('ذ', 'ذال', 'ذرة', '🌽'),
  letter('ر', 'راء', 'روبوت', '🤖'),
  letter('ز', 'زاي', 'زرافة', '🦒'),
  letter('س', 'سين', 'سمكة', '🐟'),
  letter('ش', 'شين', 'شمس', '☀️'),
  letter('ص', 'صاد', 'صاروخ', '🚀'),
  letter('ض', 'ضاد', 'ضفدع', '🐸'),
  letter('ط', 'طاء', 'طائرة', '✈️'),
  letter('ظ', 'ظاء', 'ظرف', '✉️'),
  letter('ع', 'عين', 'عنب', '🍇'),
  letter('غ', 'غين', 'غزال', '🦌'),
  letter('ف', 'فاء', 'فيل', '🐘'),
  letter('ق', 'قاف', 'قمر', '🌙'),
  letter('ك', 'كاف', 'كلب', '🐶'),
  letter('ل', 'لام', 'ليمون', '🍋'),
  letter('م', 'ميم', 'موز', '🍌'),
  letter('ن', 'نون', 'نحلة', '🐝'),
  letter('ه', 'هاء', 'هدية', '🎁'),
  letter('و', 'واو', 'وردة', '🌹'),
  letter('ي', 'ياء', 'يد', '✋'),
];
 
const _numNames = [
  'واحد', 'اثنان', 'ثلاثة', 'أربعة', 'خمسة',
  'ستة', 'سبعة', 'ثمانية', 'تسعة', 'عشرة'
];
const _numSay = [
  'وَاحِد', 'اثْنَان', 'ثَلَاثَة', 'أَرْبَعَة', 'خَمْسَة',
  'سِتَّة', 'سَبْعَة', 'ثَمَانِيَة', 'تِسْعَة', 'عَشَرَة'
];
const _numSyms = ['١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩', '١٠'];
const _numPics = ['🍎', '🐥', '🎈', '⭐', '🍓', '🐠', '🌸', '🚗', '🍪', '🦋'];
 
String _rep(String e, int n) =>
    List.generate(n, (i) => (i == 5 ? '\n' : '') + e).join();
 
final numberItems = List<Item>.generate(
  10,
  (i) => Item(_numSyms[i], _numNames[i], _rep(_numPics[i], i + 1),
      _numSay[i], 'أَيْنَ الرَّقْمُ ${_numSay[i]}؟'),
);
 
final colorItems = <Item>[
  const Item('●', 'أحمر', '🍓', 'أَحْمَر', 'أَيْنَ اللَّوْنُ الْأَحْمَر؟', Colors.red),
  const Item('●', 'أصفر', '🍌', 'أَصْفَر', 'أَيْنَ اللَّوْنُ الْأَصْفَر؟', Colors.amber),
  const Item('●', 'أخضر', '🌳', 'أَخْضَر', 'أَيْنَ اللَّوْنُ الْأَخْضَر؟', Colors.green),
  const Item('●', 'أزرق', '🌊', 'أَزْرَق', 'أَيْنَ اللَّوْنُ الْأَزْرَق؟', Colors.blue),
  const Item('●', 'برتقالي', '🍊', 'بُرْتُقَالِيّ', 'أَيْنَ اللَّوْنُ الْبُرْتُقَالِيّ؟',
      Colors.orange),
  const Item('●', 'بنفسجي', '🍇', 'بَنَفْسَجِيّ', 'أَيْنَ اللَّوْنُ الْبَنَفْسَجِيّ؟',
      Colors.purple),
  const Item('●', 'وردي', '🌸', 'وَرْدِيّ', 'أَيْنَ اللَّوْنُ الْوَرْدِيّ؟', Colors.pink),
  const Item('●', 'بني', '🐻', 'بُنِّيّ', 'أَيْنَ اللَّوْنُ الْبُنِّيّ؟', Colors.brown),
];
 
Item _animal(String w, String sp, String e) =>
    Item(w, w, e, sp, 'أَيْنَ $sp؟');
 
final animalItems = <Item>[
  _animal('فيل', 'فِيل', '🐘'),
  _animal('أسد', 'أَسَد', '🦁'),
  _animal('قرد', 'قِرْد', '🐵'),
  _animal('بقرة', 'بَقَرَة', '🐄'),
  _animal('حصان', 'حِصَان', '🐴'),
  _animal('خروف', 'خَرُوف', '🐑'),
  _animal('دجاجة', 'دَجَاجَة', '🐔'),
  _animal('قطة', 'قِطَّة', '🐱'),
  _animal('كلب', 'كَلْب', '🐶'),
  _animal('أرنب', 'أَرْنَب', '🐰'),
  _animal('بطة', 'بَطَّة', '🦆'),
  _animal('سمكة', 'سَمَكَة', '🐟'),
];
 
Item _it(String w, String sp, String e, String ask) => Item(w, w, e, sp, ask);
 
final shapeItems = <Item>[
  _it('دائرة', 'دَائِرَة', '🔴', 'أَيْنَ الدَّائِرَة؟'),
  _it('مربع', 'مُرَبَّع', '🟦', 'أَيْنَ الْمُرَبَّع؟'),
  _it('مثلث', 'مُثَلَّث', '🔺', 'أَيْنَ الْمُثَلَّث؟'),
  _it('نجمة', 'نَجْمَة', '⭐', 'أَيْنَ النَّجْمَة؟'),
  _it('قلب', 'قَلْب', '❤️', 'أَيْنَ الْقَلْب؟'),
  _it('معين', 'مُعَيَّن', '🔷', 'أَيْنَ الْمُعَيَّن؟'),
];
 
final bodyItems = <Item>[
  _it('عين', 'عَيْن', '👁️', 'أَيْنَ الْعَيْن؟'),
  _it('أذن', 'أُذُن', '👂', 'أَيْنَ الْأُذُن؟'),
  _it('أنف', 'أَنْف', '👃', 'أَيْنَ الْأَنْف؟'),
  _it('فم', 'فَم', '👄', 'أَيْنَ الْفَم؟'),
  _it('يد', 'يَد', '✋', 'أَيْنَ الْيَد؟'),
  _it('قدم', 'قَدَم', '🦶', 'أَيْنَ الْقَدَم؟'),
  _it('سن', 'سِنّ', '🦷', 'أَيْنَ السِّنّ؟'),
];
 
final vehicleItems = <Item>[
  _it('سيارة', 'سَيَّارَة', '🚗', 'أَيْنَ السَّيَّارَة؟'),
  _it('حافلة', 'حَافِلَة', '🚌', 'أَيْنَ الْحَافِلَة؟'),
  _it('طائرة', 'طَائِرَة', '✈️', 'أَيْنَ الطَّائِرَة؟'),
  _it('قطار', 'قِطَار', '🚂', 'أَيْنَ الْقِطَار؟'),
  _it('سفينة', 'سَفِينَة', '🚢', 'أَيْنَ السَّفِينَة؟'),
  _it('دراجة', 'دَرَّاجَة', '🚲', 'أَيْنَ الدَّرَّاجَة؟'),
  _it('صاروخ', 'صَارُوخ', '🚀', 'أَيْنَ الصَّارُوخ؟'),
];
 
const stickers = [
  '🦄', '🐼', '🦋', '🐬', '🚀', '🌈', '🍭', '🎠', '🐞', '🦖',
  '🎨', '🎸', '🐯', '🍦', '🐢', '🦜', '🏰', '🎂', '🐳', '👑'
];
 
class Cat {
  final String title, emoji;
  final MaterialColor color;
  final List<Item> items;
  Cat(this.title, this.emoji, this.color, this.items);
}
 
final cats = <Cat>[
  Cat('الحروف', '🔤', Colors.orange, letterItems),
  Cat('الأرقام', '🔢', Colors.blue, numberItems),
  Cat('الألوان', '🎨', Colors.pink, colorItems),
  Cat('الحيوانات', '🦁', Colors.green, animalItems),
  Cat('الأشكال', '🔷', Colors.teal, shapeItems),
  Cat('جسمي', '🖐️', Colors.red, bodyItems),
  Cat('مركبات', '🚗', Colors.indigo, vehicleItems),
];
 
class Medal {
  final int need;
  final String icon, name;
  const Medal(this.need, this.icon, this.name);
}
 
const medals = [
  Medal(5, '🥉', 'مبتدئ'),
  Medal(15, '🥈', 'ماهر'),
  Medal(30, '🥇', 'بطل'),
  Medal(60, '👑', 'ملك التعلّم'),
];
 
const palette = <MaterialColor>[
  Colors.red,
  Colors.orange,
  Colors.green,
  Colors.blue,
  Colors.purple,
  Colors.teal,
  Colors.pink,
];
 
const bgTop = Color(0xFFFFF8E1);
 
// ===================== التطبيق =====================
class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'حروفي',
        locale: const Locale('ar'),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),
        home: const Home(),
      );
}
 
// ===================== عناصر مشتركة =====================
class Bg extends StatelessWidget {
  final Widget child;
  const Bg({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bgTop, Color(0xFFFCE4EC), Color(0xFFE1F5FE)],
          ),
        ),
        child: child,
      );
}
 
class Bounce extends StatefulWidget {
  final Widget child;
  final double amount;
  const Bounce({super.key, required this.child, this.amount = 14});
  @override
  State<Bounce> createState() => _BounceState();
}
 
class _BounceState extends State<Bounce> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat(reverse: true);
 
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: c,
        builder: (_, child) => Transform.translate(
            offset: Offset(0, -widget.amount * Curves.easeInOut.transform(c.value)),
            child: child),
        child: widget.child,
      );
}
 
class MenuCard extends StatelessWidget {
  final String title, emoji;
  final Color color;
  final VoidCallback onTap;
  const MenuCard(
      {super.key,
      required this.title,
      required this.emoji,
      required this.color,
      required this.onTap});
 
  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 7),
            child: Material(
              color: color,
              elevation: 6,
              shadowColor: color.withValues(alpha: .5),
              borderRadius: BorderRadius.circular(32),
              child: InkWell(
                borderRadius: BorderRadius.circular(32),
                onTap: onTap,
                child: Container(
                  height: 86,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Text(emoji, style: const TextStyle(fontSize: 42)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(title,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold)),
                      ),
                      const Icon(Icons.arrow_forward_rounded,
                          color: Colors.white, size: 30),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
 
Widget starChip() => ValueListenableBuilder<int>(
      valueListenable: stars,
      builder: (_, v, __) => Container(
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
            color: Colors.amber.shade100,
            borderRadius: BorderRadius.circular(30)),
        child: Text('⭐ $v',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      ),
    );
 
void go(BuildContext c, Widget p) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => p));
 
// ===================== الرئيسية =====================
class Home extends StatelessWidget {
  const Home({super.key});
 
  @override
  Widget build(BuildContext context) => Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          actions: [
            IconButton(
              icon: Icon(Icons.settings,
                  color: Colors.deepPurple.shade200, size: 30),
              onPressed: () => openSettings(context),
            ),
          ],
        ),
        body: Bg(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Bounce(
                      child: GestureDetector(
                        onTap: () => say('أَهْلًا يَا ${greetName()}! هَيَّا نَتَعَلَّم'),
                        child:
                            const Text('🐻', style: TextStyle(fontSize: 100)),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 22, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: .08),
                              blurRadius: 12)
                        ],
                      ),
                      child: ValueListenableBuilder<String>(
                        valueListenable: childName,
                        builder: (_, n, __) => Text(
                            n.trim().isEmpty
                                ? 'أهلاً يا بطل! هيا نتعلّم 👋'
                                : 'أهلاً يا ${n.trim()}! هيا نتعلّم 👋',
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepPurple)),
                      ),
                    ),
                    const Text('حروفي',
                        style: TextStyle(
                            fontSize: 60,
                            fontWeight: FontWeight.w900,
                            color: Colors.deepPurple,
                            height: 1.3)),
                    GestureDetector(
                      onTap: () => go(
                          context,
                          LearnPage(
                              cat: cats[0],
                              start: letterItems.indexOf(letterOfDay()))),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          border:
                              Border.all(color: Colors.amber.shade300, width: 3),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.amber.withValues(alpha: .3),
                                blurRadius: 12,
                                offset: const Offset(0, 4))
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 62,
                              height: 62,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                  color: Colors.deepPurple.shade50,
                                  shape: BoxShape.circle),
                              child: Text(letterOfDay().sym,
                                  style: const TextStyle(
                                      fontSize: 40,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.deepPurple)),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('حرف اليوم',
                                    style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.bold)),
                                Text(letterOfDay().word,
                                    style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Text(letterOfDay().pic,
                                style: const TextStyle(fontSize: 40)),
                            const SizedBox(width: 8),
                            Icon(Icons.volume_up_rounded,
                                color: Colors.amber.shade700, size: 30),
                          ],
                        ),
                      ),
                    ),
                    MenuCard(
                        title: 'تعلّم',
                        emoji: '📖',
                        color: Colors.orange,
                        onTap: () => go(context, const PickPage(learn: true))),
                    MenuCard(
                        title: 'ألعاب',
                        emoji: '🎈',
                        color: Colors.green,
                        onTap: () => go(context, const GamesPage())),
                    MenuCard(
                        title: 'نجومي',
                        emoji: '🏅',
                        color: Colors.purple,
                        onTap: () => go(context, const RewardsPage())),
                    starChip(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
 
// ===================== اختيار القسم =====================
class PickPage extends StatelessWidget {
  final bool learn;
  const PickPage({super.key, required this.learn});
 
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            backgroundColor: bgTop,
            centerTitle: true,
            title: Text(learn ? 'ماذا نتعلّم؟' : 'ماذا نلعب؟')),
        body: Bg(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: cats
                      .map((c) => MenuCard(
                            title: c.title,
                            emoji: c.emoji,
                            color: c.color.shade400,
                            onTap: () => go(context,
                                learn ? LearnPage(cat: c) : QuizPage(cat: c)),
                          ))
                      .toList(),
                ),
              ),
            ),
          ),
        ),
      );
}
 
// ===================== التعلّم =====================
class LearnPage extends StatefulWidget {
  final Cat cat;
  final int start;
  const LearnPage({super.key, required this.cat, this.start = 0});
  @override
  State<LearnPage> createState() => _LearnPageState();
}
 
class _LearnPageState extends State<LearnPage> {
  late final PageController pc = PageController(initialPage: widget.start);
  late int cur = widget.start;
 
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) say(widget.cat.items[widget.start].say);
    });
  }
 
  @override
  void dispose() {
    pc.dispose();
    stopSay();
    super.dispose();
  }
 
  void step(int d) {
    final t = cur + d;
    if (t < 0 || t >= widget.cat.items.length) return;
    pc.animateToPage(t,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic);
  }
 
  Widget round(IconData icon, VoidCallback onTap, Color c) => ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          shape: const CircleBorder(),
          padding: const EdgeInsets.all(20),
          backgroundColor: c,
          foregroundColor: Colors.white,
          elevation: 5,
        ),
        child: Icon(icon, size: 38),
      );
 
  @override
  Widget build(BuildContext context) {
    final items = widget.cat.items;
    final c = widget.cat.color;
    return Scaffold(
      appBar: AppBar(
          backgroundColor: bgTop,
          centerTitle: true,
          title: Text(widget.cat.title)),
      body: Bg(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
                child: LinearProgressIndicator(
                  value: (cur + 1) / items.length,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(8),
                  color: c,
                  backgroundColor: Colors.white,
                ),
              ),
              Text('${cur + 1} / ${items.length}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              Expanded(
                child: PageView.builder(
                  controller: pc,
                  itemCount: items.length,
                  onPageChanged: (i) {
                    setState(() => cur = i);
                    say(items[i].say);
                  },
                  itemBuilder: (_, i) => ItemCard(
                      item: items[i],
                      color: c,
                      onTap: () => say(items[i].say)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    round(Icons.arrow_back_rounded, () => step(-1),
                        Colors.blueGrey),
                    round(Icons.arrow_forward_rounded, () => step(1), c),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
 
class ItemCard extends StatefulWidget {
  final Item item;
  final MaterialColor color;
  final VoidCallback onTap;
  const ItemCard(
      {super.key,
      required this.item,
      required this.color,
      required this.onTap});
  @override
  State<ItemCard> createState() => _ItemCardState();
}
 
class _ItemCardState extends State<ItemCard> {
  double scale = 1;
 
  Future<void> pop() async {
    widget.onTap();
    setState(() => scale = 1.3);
    await Future.delayed(const Duration(milliseconds: 180));
    if (mounted) setState(() => scale = 1);
  }
 
  @override
  Widget build(BuildContext context) {
    final c = widget.color;
    final x = widget.item;
    return GestureDetector(
      onTap: pop,
      child: Container(
        margin: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: c.shade200, width: 6),
          boxShadow: [
            BoxShadow(
                color: c.withValues(alpha: .35),
                blurRadius: 30,
                offset: const Offset(0, 12))
          ],
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(x.sym,
                      style: TextStyle(
                          fontSize: x.sym.length > 2 ? 80 : 150,
                          fontWeight: FontWeight.w900,
                          color: x.color ?? c.shade600,
                          height: 1.1)),
                  AnimatedScale(
                    scale: scale,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.elasticOut,
                    child: Text(x.pic,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 90)),
                  ),
                  const SizedBox(height: 10),
                  if (x.sym != x.word)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 8),
                      decoration: BoxDecoration(
                          color: c.shade50,
                          borderRadius: BorderRadius.circular(30)),
                      child: Text(x.word,
                          style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              color: c.shade800)),
                    ),
                  const SizedBox(height: 10),
                  const Text('المسي الصورة لتسمعي 🔊',
                      style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
 
// ===================== اللعبة (اختر الصورة) =====================
class QuizPage extends StatefulWidget {
  final Cat cat;
  const QuizPage({super.key, required this.cat});
  @override
  State<QuizPage> createState() => _QuizPageState();
}
 
class _QuizPageState extends State<QuizPage>
    with SingleTickerProviderStateMixin {
  static const total = 10;
  final r = Random();
  late final AnimationController shake = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 400));
  late Item target;
  late List<Item> options;
  int round = 0, score = 0;
  Item? chosen;
  bool locked = false, missed = false;
 
  @override
  void initState() {
    super.initState();
    newRound();
    askLater();
  }
 
  @override
  void dispose() {
    shake.dispose();
    stopSay();
    super.dispose();
  }
 
  void askLater() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted && round < total) say(target.ask);
    });
  }
 
  void newRound() {
    final all = [...widget.cat.items]..shuffle(r);
    options = all.take(3).toList();
    target = options[r.nextInt(3)];
    chosen = null;
    locked = false;
    missed = false;
  }
 
  Future<void> pick(Item x) async {
    if (locked) return;
    setState(() {
      chosen = x;
      locked = true;
    });
    if (x == target) {
      say('أَحْسَنْتَ');
      if (!missed) {
        score++;
        addStar();
      }
      await Future.delayed(const Duration(milliseconds: 1300));
      if (!mounted) return;
      setState(() {
        round++;
        if (round < total) newRound();
      });
      if (round >= total) {
        say('أَحْسَنْتَ يَا بَطَل');
      } else {
        askLater();
      }
    } else {
      missed = true;
      say('حَاوِلْ مَرَّةً أُخْرَى');
      shake.forward(from: 0);
      await Future.delayed(const Duration(milliseconds: 1000));
      if (!mounted) return;
      setState(() {
        chosen = null;
        locked = false;
      });
    }
  }
 
  Widget tile(Item o) {
    final isChosen = chosen == o;
    final correct = isChosen && o == target;
    final wrong = isChosen && o != target;
    final bg = correct
        ? Colors.green.shade100
        : wrong
            ? Colors.red.shade100
            : Colors.white;
    final border = correct
        ? Colors.green
        : wrong
            ? Colors.red
            : Colors.blue.shade200;
    return AnimatedBuilder(
      animation: shake,
      builder: (_, child) => Transform.translate(
          offset: Offset(wrong ? sin(shake.value * pi * 6) * 10 : 0, 0),
          child: child),
      child: AnimatedScale(
        scale: correct ? 1.15 : 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        child: GestureDetector(
          onTap: () => pick(o),
          child: Container(
            width: 104,
            height: 104,
            padding: const EdgeInsets.all(8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: border, width: 4),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: .08),
                    blurRadius: 10,
                    offset: const Offset(0, 5))
              ],
            ),
            child: FittedBox(
              child: Text(o.pic,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 56)),
            ),
          ),
        ),
      ),
    );
  }
 
  Widget result() => Scaffold(
        body: ConfettiBg(
          child: SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Bounce(
                      child: Text('🏆', style: TextStyle(fontSize: 120))),
                  const Text('أحسنت يا بطل!',
                      style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          color: Colors.deepPurple)),
                  const SizedBox(height: 8),
                  Text('جمعت ⭐ $score من $total',
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  MenuCard(
                      title: 'العب مرة ثانية',
                      emoji: '🔄',
                      color: Colors.green,
                      onTap: () {
                        setState(() {
                          round = 0;
                          score = 0;
                          newRound();
                        });
                        askLater();
                      }),
                  MenuCard(
                      title: 'الرئيسية',
                      emoji: '🏠',
                      color: Colors.orange,
                      onTap: () =>
                          Navigator.popUntil(context, (route) => route.isFirst)),
                ],
              ),
            ),
          ),
        ),
      );
 
  @override
  Widget build(BuildContext context) {
    if (round >= total) return result();
    final msg = chosen == null
        ? 'اسمعي ثم اختاري الصورة الصحيحة'
        : (chosen == target ? '🎉 أحسنت يا بطل!' : '🙂 حاول مرة ثانية');
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bgTop,
        centerTitle: true,
        title: Text(widget.cat.title),
        actions: [starChip()],
      ),
      body: Bg(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: round / total,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.green,
                  backgroundColor: Colors.white,
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => say(target.ask),
                  child: Container(
                    width: 170,
                    height: 170,
                    padding: const EdgeInsets.all(16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.deepOrange.withValues(alpha: .25),
                            blurRadius: 24,
                            offset: const Offset(0, 10))
                      ],
                    ),
                    child: FittedBox(
                      child: Text(target.sym,
                          style: TextStyle(
                              fontSize: 110,
                              fontWeight: FontWeight.w900,
                              color: target.color ?? Colors.deepOrange,
                              height: 1.2)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text('اضغطي على الدائرة لتسمعي السؤال 🔊',
                    style: TextStyle(fontSize: 16, color: Colors.grey)),
                const SizedBox(height: 10),
                Text(msg,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.bold)),
                const Spacer(),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 14,
                  runSpacing: 14,
                  children: options.map(tile).toList(),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
 
// ===================== ارسم الحرف =====================
class Pen extends CustomPainter {
  final List<List<Offset>> strokes;
  Pen(this.strokes);
 
  @override
  void paint(Canvas canvas, Size size) {
    for (var si = 0; si < strokes.length; si++) {
      final s = strokes[si];
      final color = palette[si % palette.length].shade400;
      if (s.length == 1) {
        canvas.drawCircle(s.first, 8, Paint()..color = color);
        continue;
      }
      final path = Path()..moveTo(s.first.dx, s.first.dy);
      for (final o in s.skip(1)) {
        path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 16
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }
 
  @override
  bool shouldRepaint(covariant Pen old) => true;
}
 
class DrawPage extends StatefulWidget {
  const DrawPage({super.key});
  @override
  State<DrawPage> createState() => _DrawPageState();
}
 
class _DrawPageState extends State<DrawPage> {
  final items = letterItems;
  int i = 0;
  final List<List<Offset>> strokes = [];
  double len = 0;
  bool finished = false;
 
  String get name => items[i].say.split('،').first;
 
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) say('تَتَبَّعْ حَرْفَ $name بِإِصْبَعِكَ');
    });
  }
 
  @override
  void dispose() {
    stopSay();
    super.dispose();
  }
 
  void next() {
    setState(() {
      i = (i + 1) % items.length;
      strokes.clear();
      len = 0;
      finished = false;
    });
    say('تَتَبَّعْ حَرْفَ $name بِإِصْبَعِكَ');
  }
 
  void done() {
    if (finished) return;
    finished = true;
    addStar();
    say('أَحْسَنْتَ');
    Future.delayed(const Duration(milliseconds: 1300), () {
      if (mounted) next();
    });
  }
 
  Widget btn(String t, Color c, VoidCallback f) => Expanded(
        child: ElevatedButton(
          onPressed: f,
          style: ElevatedButton.styleFrom(
            backgroundColor: c,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          ),
          child: Text(t,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ),
      );
 
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: bgTop,
          centerTitle: true,
          title: const Text('تتبّع الحرف'),
          actions: [starChip()],
        ),
        body: Bg(
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => say(name),
                  child: Text('تتبّع حرف $name ✏️',
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: Colors.orange.shade200, width: 5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Center(
                            child: FittedBox(
                              child: Padding(
                                padding: const EdgeInsets.all(30),
                                child: Stack(children: [
                                  Text(items[i].sym,
                                      style: TextStyle(
                                          fontSize: 300,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.grey.shade200)),
                                  Text(items[i].sym,
                                      style: TextStyle(
                                          fontSize: 300,
                                          fontWeight: FontWeight.w900,
                                          foreground: Paint()
                                            ..style = PaintingStyle.stroke
                                            ..strokeWidth = 4
                                            ..color = Colors.grey.shade500)),
                                ]),
                              ),
                            ),
                          ),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onPanStart: (d) =>
                                setState(() => strokes.add([d.localPosition])),
                            onPanUpdate: (d) {
                              setState(() {
                                final last = strokes.last.last;
                                len += (d.localPosition - last).distance;
                                strokes.last.add(d.localPosition);
                              });
                              if (!finished && len > 800) done();
                            },
                            child: CustomPaint(painter: Pen(strokes)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                  child: Row(
                    children: [
                      btn('مسح 🧽', Colors.blueGrey,
                          () => setState(() {
                            strokes.clear();
                            len = 0;
                            finished = false;
                          })),
                      const SizedBox(width: 12),
                      btn('تمّ ✅', Colors.green, done),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
 
// ===================== نجومي =====================
class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});
 
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            backgroundColor: bgTop,
            centerTitle: true,
            title: const Text('نجومي')),
        body: Bg(
          child: SafeArea(
            child: ValueListenableBuilder<int>(
              valueListenable: stars,
              builder: (_, v, __) {
                final next = medals.where((m) => v < m.need).toList();
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Bounce(
                          child: Text('⭐', style: TextStyle(fontSize: 90))),
                      Text('$v',
                          style: const TextStyle(
                              fontSize: 60, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      if (next.isEmpty)
                        const Text('أنت ملك التعلّم! 👑',
                            style: TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold))
                      else ...[
                        Text(
                            'باقي ${next.first.need - v} نجوم لتحصل على ${next.first.icon}',
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: v / next.first.need,
                          minHeight: 14,
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.amber,
                          backgroundColor: Colors.white,
                        ),
                      ],
                      const SizedBox(height: 24),
                      const Text('ملصقاتي 🌟',
                          style: TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 10,
                        runSpacing: 10,
                        children: List.generate(stickers.length, (k) {
                          final got = v >= (k + 1) * 3;
                          return Container(
                            width: 64,
                            height: 64,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                                color: got ? Colors.white : Colors.black12,
                                borderRadius: BorderRadius.circular(18)),
                            child: Text(got ? stickers[k] : '🔒',
                                style: TextStyle(fontSize: got ? 38 : 26)),
                          );
                        }),
                      ),
                      const Text('ملصق جديد كل 3 نجوم ⭐',
                          style: TextStyle(fontSize: 16, color: Colors.grey)),
                      const SizedBox(height: 24),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 14,
                        runSpacing: 14,
                        children: medals.map((m) {
                          final got = v >= m.need;
                          return Opacity(
                            opacity: got ? 1 : .4,
                            child: Container(
                              width: 150,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color:
                                    got ? Colors.amber.shade100 : Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                    color: Colors.amber.shade300, width: 3),
                              ),
                              child: Column(
                                children: [
                                  Text(got ? m.icon : '🔒',
                                      style: const TextStyle(fontSize: 50)),
                                  Text(m.name,
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold)),
                                  Text('${m.need} ⭐'),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
}
 
// ==================================================================
// ===================== الألعاب الجديدة =============================
// ==================================================================
 
final _r = Random();
 
// ---------- قائمة الألعاب ----------
class GamesPage extends StatelessWidget {
  const GamesPage({super.key});
 
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: bgTop,
          centerTitle: true,
          title: const Text('ألعاب'),
          actions: [starChip()],
        ),
        body: Bg(
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  MenuCard(
                      title: 'اختر الصورة',
                      emoji: '🖼️',
                      color: Colors.green,
                      onTap: () => go(context, PickPage(learn: false))),
                  MenuCard(
                      title: 'تتبّع الحرف',
                      emoji: '✏️',
                      color: Colors.blue,
                      onTap: () => go(context, const DrawPage())),
                  MenuCard(
                      title: 'بالونات',
                      emoji: '🎈',
                      color: Colors.red,
                      onTap: () => go(context, const BalloonPage())),
                  MenuCard(
                      title: 'لعبة الذاكرة',
                      emoji: '🧠',
                      color: Colors.purple,
                      onTap: () => go(context, const MemoryPage())),
                  MenuCard(
                      title: 'كم عددهم؟',
                      emoji: '🔢',
                      color: Colors.teal,
                      onTap: () => go(context, const CountPage())),
                  MenuCard(
                      title: 'من المختلف؟',
                      emoji: '🕵️',
                      color: Colors.orange,
                      onTap: () => go(context, const OddPage())),
                  MenuCard(
                      title: 'استمع واختر',
                      emoji: '👂',
                      color: Colors.indigo,
                      onTap: () => go(context, const ListenPage())),
                  MenuCard(
                      title: 'رتّب الأرقام',
                      emoji: '🧩',
                      color: Colors.pink,
                      onTap: () => go(context, const OrderPage())),
                  MenuCard(
                      title: 'أول حرف',
                      emoji: '🔤',
                      color: Colors.deepOrange,
                      onTap: () => go(context, const FirstLetterPage())),
                  MenuCard(
                      title: 'ظلّ الصورة',
                      emoji: '🌑',
                      color: Colors.blueGrey,
                      onTap: () => go(context, const ShadowPage())),
                  MenuCard(
                      title: 'أكمل النمط',
                      emoji: '🔁',
                      color: Colors.cyan.shade700,
                      onTap: () => go(context, const PatternPage())),
                  MenuCard(
                      title: 'الأكبر والأصغر',
                      emoji: '⚖️',
                      color: Colors.brown,
                      onTap: () => go(context, const BiggerPage())),
                  MenuCard(
                      title: 'ذاكرة الحروف',
                      emoji: '🃏',
                      color: Colors.deepPurple,
                      onTap: () => go(context, const LetterMemoryPage())),
                  MenuCard(
                      title: 'لوحة الرسم',
                      emoji: '🖌️',
                      color: Colors.pink,
                      onTap: () => go(context, const PaintPage())),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      );
}
 
// ---------- شاشة النتيجة المشتركة ----------
class ResultView extends StatelessWidget {
  final int score, total;
  final String? line;
  final String againText;
  final VoidCallback again;
  const ResultView(
      {super.key,
      required this.score,
      required this.total,
      required this.again,
      this.line,
      this.againText = 'العب مرة ثانية'});
 
  @override
  Widget build(BuildContext context) => Scaffold(
        body: ConfettiBg(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Bounce(
                        child: Text('🏆', style: TextStyle(fontSize: 120))),
                    const Text('أحسنت يا بطل!',
                        style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w900,
                            color: Colors.deepPurple)),
                    const SizedBox(height: 8),
                    Text(line ?? 'جمعت ⭐ $score من $total',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 26, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 24),
                    MenuCard(
                        title: againText,
                        emoji: '🔄',
                        color: Colors.green,
                        onTap: again),
                    MenuCard(
                        title: 'الألعاب',
                        emoji: '🏠',
                        color: Colors.orange,
                        onTap: () => Navigator.pop(context)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
 
// ---------- قالب الأسئلة المشترك (3 ألعاب تستخدمه) ----------
class Q {
  final String say;
  final String hint;
  final Widget top;
  final List<String> opts;
  final int answer;
  Q(this.say, this.hint, this.top, this.opts, this.answer);
}
 
class QuizShell extends StatefulWidget {
  final String title;
  final int total;
  final Q Function() make;
  const QuizShell(
      {super.key, required this.title, required this.make, this.total = 8});
  @override
  State<QuizShell> createState() => _QuizShellState();
}
 
class _QuizShellState extends State<QuizShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController shake = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 400));
  late Q q;
  int round = 0, score = 0;
  int? chosen;
  bool locked = false, missed = false;
 
  @override
  void initState() {
    super.initState();
    q = widget.make();
    askLater();
  }
 
  @override
  void dispose() {
    shake.dispose();
    stopSay();
    super.dispose();
  }
 
  void askLater() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted && round < widget.total) say(q.say);
    });
  }
 
  Future<void> pick(int i) async {
    if (locked) return;
    setState(() {
      chosen = i;
      locked = true;
    });
    if (i == q.answer) {
      say('أَحْسَنْتَ');
      if (!missed) {
        score++;
        addStar();
      }
      await Future.delayed(const Duration(milliseconds: 1300));
      if (!mounted) return;
      setState(() {
        round++;
        if (round < widget.total) {
          q = widget.make();
          chosen = null;
          locked = false;
          missed = false;
        }
      });
      if (round >= widget.total) {
        say('أَحْسَنْتَ يَا بَطَل');
      } else {
        askLater();
      }
    } else {
      missed = true;
      say('حَاوِلْ مَرَّةً أُخْرَى');
      shake.forward(from: 0);
      await Future.delayed(const Duration(milliseconds: 1000));
      if (!mounted) return;
      setState(() {
        chosen = null;
        locked = false;
      });
    }
  }
 
  Widget tile(int i) {
    final isChosen = chosen == i;
    final correct = isChosen && i == q.answer;
    final wrong = isChosen && i != q.answer;
    final bg = correct
        ? Colors.green.shade100
        : wrong
            ? Colors.red.shade100
            : Colors.white;
    final border = correct
        ? Colors.green
        : wrong
            ? Colors.red
            : Colors.blue.shade200;
    return AnimatedBuilder(
      animation: shake,
      builder: (_, child) => Transform.translate(
          offset: Offset(wrong ? sin(shake.value * pi * 6) * 10 : 0, 0),
          child: child),
      child: AnimatedScale(
        scale: correct ? 1.15 : 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        child: GestureDetector(
          onTap: () => pick(i),
          child: Container(
            width: 104,
            height: 104,
            padding: const EdgeInsets.all(10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: border, width: 4),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: .08),
                    blurRadius: 10,
                    offset: const Offset(0, 5))
              ],
            ),
            child: FittedBox(
              child: Text(q.opts[i],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 56, fontWeight: FontWeight.w900)),
            ),
          ),
        ),
      ),
    );
  }
 
  @override
  Widget build(BuildContext context) {
    if (round >= widget.total) {
      return ResultView(
        score: score,
        total: widget.total,
        again: () {
          setState(() {
            round = 0;
            score = 0;
            q = widget.make();
            chosen = null;
            locked = false;
            missed = false;
          });
          askLater();
        },
      );
    }
    final msg = chosen == null
        ? q.hint
        : (chosen == q.answer ? '🎉 أحسنت يا بطل!' : '🙂 حاول مرة ثانية');
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bgTop,
        centerTitle: true,
        title: Text(widget.title),
        actions: [starChip()],
      ),
      body: Bg(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: round / widget.total,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.green,
                  backgroundColor: Colors.white,
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => say(q.say),
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 160),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(36),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.deepPurple.withValues(alpha: .2),
                            blurRadius: 24,
                            offset: const Offset(0, 10))
                      ],
                    ),
                    child: Center(child: FittedBox(child: q.top)),
                  ),
                ),
                const SizedBox(height: 8),
                const Text('اضغطي على المربع لتسمعي السؤال 🔊',
                    style: TextStyle(fontSize: 16, color: Colors.grey)),
                const SizedBox(height: 8),
                Text(msg,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.bold)),
                const Spacer(),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 14,
                  runSpacing: 14,
                  children: List.generate(q.opts.length, tile),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
 
// ---------- كم عددهم؟ ----------
class CountPage extends StatelessWidget {
  const CountPage({super.key});
 
  @override
  Widget build(BuildContext context) => QuizShell(
        title: 'كم عددهم؟',
        make: () {
          final n = 1 + _r.nextInt(5);
          final e = _numPics[_r.nextInt(_numPics.length)];
          final nums = <int>{n};
          while (nums.length < 3) {
            nums.add(1 + _r.nextInt(6));
          }
          final list = nums.toList()..shuffle(_r);
          return Q(
            'عُدَّ مَعِي. كَمْ عَدَدُهُمْ؟',
            'عدّي الصور ثم اختاري الرقم',
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: List.generate(
                  n, (_) => Text(e, style: const TextStyle(fontSize: 54))),
            ),
            list.map((v) => _numSyms[v - 1]).toList(),
            list.indexOf(n),
          );
        },
      );
}
 
// ---------- من المختلف؟ ----------
const _groups = [
  ['🐶', '🐱', '🐰', '🦁', '🐘', '🐵', '🐄', '🐴'],
  ['🍎', '🍌', '🍇', '🍓', '🍊', '🍋'],
  ['🚗', '🚌', '✈️', '🚀', '🚲', '🚂'],
  ['☀️', '🌙', '⭐', '☁️', '🌈'],
];
 
class OddPage extends StatelessWidget {
  const OddPage({super.key});
 
  @override
  Widget build(BuildContext context) => QuizShell(
        title: 'من المختلف؟',
        make: () {
          final ids = [0, 1, 2, 3]..shuffle(_r);
          final a = List<String>.from(_groups[ids[0]])..shuffle(_r);
          final b = _groups[ids[1]][_r.nextInt(_groups[ids[1]].length)];
          final opts = [...a.take(3), b]..shuffle(_r);
          return Q(
            'أَيُّهَا مُخْتَلِف؟ اِخْتَرِ الصُّورَةَ الْمُخْتَلِفَة',
            'اختاري الصورة المختلفة',
            const Text('🕵️', style: TextStyle(fontSize: 100)),
            opts,
            opts.indexOf(b),
          );
        },
      );
}
 
// ---------- استمع واختر ----------
class ListenPage extends StatelessWidget {
  const ListenPage({super.key});
 
  @override
  Widget build(BuildContext context) => QuizShell(
        title: 'استمع واختر',
        make: () {
          final pool = [letterItems, colorItems, animalItems][_r.nextInt(3)];
          final all = [...pool]..shuffle(_r);
          final opts = all.take(3).toList();
          final t = opts[_r.nextInt(3)];
          return Q(
            t.ask,
            'اسمعي ثم اختاري الصورة',
            const Text('👂', style: TextStyle(fontSize: 100)),
            opts.map((o) => o.pic).toList(),
            opts.indexOf(t),
          );
        },
      );
}
 
// ---------- بالونات ----------
class BalloonPage extends StatefulWidget {
  const BalloonPage({super.key});
  @override
  State<BalloonPage> createState() => _BalloonPageState();
}
 
class _BalloonPageState extends State<BalloonPage>
    with SingleTickerProviderStateMixin {
  static const total = 8;
  late final AnimationController ctl =
      AnimationController(vsync: this, duration: const Duration(seconds: 14))
        ..repeat();
  late List<Item> balloons;
  late Item target;
  late List<double> xs, phases;
  late List<bool> popped;
  int round = 0, score = 0;
  bool missed = false, busy = false;
 
  String get name => target.say.split('،').first;
 
  @override
  void initState() {
    super.initState();
    newRound();
    askLater();
  }
 
  @override
  void dispose() {
    ctl.dispose();
    stopSay();
    super.dispose();
  }
 
  void askLater() {
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted && round < total) say('فَرْقِعْ بَالُونَ حَرْفِ $name');
    });
  }
 
  void newRound() {
    final all = [...letterItems]..shuffle(_r);
    balloons = all.take(4).toList();
    target = balloons[_r.nextInt(4)];
    xs = [0.02, 0.27, 0.52, 0.77]..shuffle(_r);
    phases = [0.0, 0.25, 0.5, 0.75]..shuffle(_r);
    popped = List.filled(4, false);
    missed = false;
    busy = false;
  }
 
  Future<void> pop(int i) async {
    if (busy || popped[i]) return;
    if (balloons[i] == target) {
      setState(() {
        popped[i] = true;
        busy = true;
      });
      say('أَحْسَنْتَ');
      if (!missed) {
        score++;
        addStar();
      }
      await Future.delayed(const Duration(milliseconds: 1400));
      if (!mounted) return;
      setState(() {
        round++;
        if (round < total) newRound();
      });
      if (round >= total) {
        say('أَحْسَنْتَ يَا بَطَل');
      } else {
        askLater();
      }
    } else {
      missed = true;
      setState(() => popped[i] = true);
      say('حَاوِلْ مَرَّةً أُخْرَى');
    }
  }
 
  Widget balloon(int i, double w, double h) {
    final t = (ctl.value + phases[i]) % 1.0;
    final y = h - t * (h + 170);
    final col = palette[(i * 2 + round) % palette.length];
    return Positioned(
      left: xs[i] * (w - 90),
      top: y,
      child: GestureDetector(
        onTap: () => pop(i),
        child: popped[i]
            ? const Text('💥', style: TextStyle(fontSize: 70))
            : Column(
                children: [
                  Container(
                    width: 90,
                    height: 110,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: col.shade300,
                      borderRadius:
                          const BorderRadius.all(Radius.elliptical(45, 55)),
                      boxShadow: [
                        BoxShadow(
                            color: col.withValues(alpha: .4),
                            blurRadius: 12,
                            offset: const Offset(0, 6))
                      ],
                    ),
                    child: Text(balloons[i].sym,
                        style: const TextStyle(
                            fontSize: 52,
                            fontWeight: FontWeight.w900,
                            color: Colors.white)),
                  ),
                  Container(width: 2, height: 36, color: Colors.grey),
                ],
              ),
      ),
    );
  }
 
  @override
  Widget build(BuildContext context) {
    if (round >= total) {
      return ResultView(
        score: score,
        total: total,
        again: () {
          setState(() {
            round = 0;
            score = 0;
            newRound();
          });
          askLater();
        },
      );
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bgTop,
        centerTitle: true,
        title: const Text('بالونات'),
        actions: [starChip()],
      ),
      body: Bg(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
                child: LinearProgressIndicator(
                  value: round / total,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.red,
                  backgroundColor: Colors.white,
                ),
              ),
              GestureDetector(
                onTap: () => say('فَرْقِعْ بَالُونَ حَرْفِ $name'),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text('فرقعي بالون حرف $name 🎈',
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.bold)),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final w = box.maxWidth, h = box.maxHeight;
                    return ClipRect(
                      child: AnimatedBuilder(
                        animation: ctl,
                        builder: (_, __) => Stack(
                          fit: StackFit.expand,
                          children: [
                            for (var i = 0; i < 4; i++) balloon(i, w, h),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
 
// ---------- لعبة الذاكرة ----------
class MemoryPage extends StatefulWidget {
  const MemoryPage({super.key});
  @override
  State<MemoryPage> createState() => _MemoryPageState();
}
 
class _MemoryPageState extends State<MemoryPage> {
  int pairs = 3, moves = 0;
  late List<Item> cards;
  late List<bool> open, done;
  int? first;
  bool busy = false, won = false;
 
  @override
  void initState() {
    super.initState();
    deal();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) say('اِبْحَثْ عَنِ الصُّوَرِ الْمُتَشَابِهَة');
    });
  }
 
  @override
  void dispose() {
    stopSay();
    super.dispose();
  }
 
  void deal() {
    final pool = [...animalItems]..shuffle(_r);
    final chosen = pool.take(pairs).toList();
    cards = [...chosen, ...chosen]..shuffle(_r);
    open = List.filled(cards.length, false);
    done = List.filled(cards.length, false);
    first = null;
    busy = false;
    moves = 0;
  }
 
  Future<void> tap(int i) async {
    if (busy || open[i] || done[i]) return;
    setState(() => open[i] = true);
    say(cards[i].say);
    if (first == null) {
      first = i;
      return;
    }
    final a = first!;
    first = null;
    moves++;
    if (cards[a] == cards[i]) {
      setState(() {
        done[a] = true;
        done[i] = true;
      });
      if (done.every((d) => d)) {
        addStar();
        say('أَحْسَنْتَ يَا بَطَل');
        await Future.delayed(const Duration(milliseconds: 1500));
        if (!mounted) return;
        setState(() => won = true);
      } else {
        say('أَحْسَنْتَ');
      }
    } else {
      busy = true;
      await Future.delayed(const Duration(milliseconds: 1000));
      if (!mounted) return;
      setState(() {
        open[a] = false;
        open[i] = false;
        busy = false;
      });
    }
  }
 
  Widget cardTile(int i) {
    final shown = open[i] || done[i];
    return GestureDetector(
      onTap: () => tap(i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: done[i]
              ? Colors.green.shade100
              : shown
                  ? Colors.white
                  : palette[i % palette.length].shade300,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
              color: done[i] ? Colors.green : Colors.white, width: 4),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: .1),
                blurRadius: 8,
                offset: const Offset(0, 4))
          ],
        ),
        child: shown
            ? Padding(
                padding: const EdgeInsets.all(10),
                child: FittedBox(
                    child: Text(cards[i].pic,
                        style: const TextStyle(fontSize: 60))),
              )
            : const Text('❓', style: TextStyle(fontSize: 44)),
      ),
    );
  }
 
  @override
  Widget build(BuildContext context) {
    if (won) {
      return ResultView(
        score: pairs,
        total: pairs,
        line: 'أنهيت اللعبة في $moves محاولة ⭐',
        againText: 'مستوى أصعب',
        again: () {
          setState(() {
            won = false;
            if (pairs < 6) pairs++;
            deal();
          });
        },
      );
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bgTop,
        centerTitle: true,
        title: const Text('لعبة الذاكرة'),
        actions: [starChip()],
      ),
      body: Bg(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 8),
              const Text('اعثري على الصور المتشابهة 🧠',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 3,
                  padding: const EdgeInsets.all(18),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: List.generate(cards.length, cardTile),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
 
// ---------- رتّب الأرقام ----------
class OrderPage extends StatefulWidget {
  const OrderPage({super.key});
  @override
  State<OrderPage> createState() => _OrderPageState();
}
 
class _OrderPageState extends State<OrderPage> {
  static const total = 5;
  int round = 0, score = 0, n = 3, next = 1;
  late List<int> order;
  bool missed = false, busy = false;
 
  @override
  void initState() {
    super.initState();
    deal();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) say('رَتِّبِ الْأَرْقَامَ مِنَ الْأَصْغَرِ إِلَى الْأَكْبَر');
    });
  }
 
  @override
  void dispose() {
    stopSay();
    super.dispose();
  }
 
  void deal() {
    n = [3, 3, 4, 4, 5][min(round, 4)];
    order = List.generate(n, (i) => i + 1)..shuffle(_r);
    next = 1;
    missed = false;
    busy = false;
  }
 
  Future<void> tap(int v) async {
    if (busy || v < next) return;
    if (v == next) {
      say(_numSay[v - 1]);
      setState(() {
        next++;
      });
      if (next > n) {
        busy = true;
        if (!missed) {
          score++;
          addStar();
        }
        await Future.delayed(const Duration(milliseconds: 1400));
        if (!mounted) return;
        setState(() {
          round++;
          if (round < total) deal();
        });
        if (round >= total) {
          say('أَحْسَنْتَ يَا بَطَل');
        } else {
          say('أَرْقَامٌ جَدِيدَة');
        }
      }
    } else {
      missed = true;
      say('حَاوِلْ مَرَّةً أُخْرَى');
    }
  }
 
  @override
  Widget build(BuildContext context) {
    if (round >= total) {
      return ResultView(
        score: score,
        total: total,
        again: () {
          setState(() {
            round = 0;
            score = 0;
            deal();
          });
        },
      );
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bgTop,
        centerTitle: true,
        title: const Text('رتّب الأرقام'),
        actions: [starChip()],
      ),
      body: Bg(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: round / total,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.pink,
                  backgroundColor: Colors.white,
                ),
                const Spacer(),
                const Text('🧩', style: TextStyle(fontSize: 90)),
                const SizedBox(height: 10),
                Text(
                    next <= n
                        ? 'اضغطي على الرقم ${_numNames[next - 1]}'
                        : '🎉 أحسنت!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.bold)),
                const Text('من الأصغر إلى الأكبر',
                    style: TextStyle(fontSize: 18, color: Colors.grey)),
                const Spacer(),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 16,
                  runSpacing: 16,
                  children: order.map((v) {
                    final ok = v < next;
                    return GestureDetector(
                      onTap: () => tap(v),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 96,
                        height: 96,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: ok
                              ? Colors.green.shade300
                              : palette[v % palette.length].shade300,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withValues(alpha: .15),
                                blurRadius: 10,
                                offset: const Offset(0, 5))
                          ],
                        ),
                        child: Text(_numSyms[v - 1],
                            style: const TextStyle(
                                fontSize: 52,
                                fontWeight: FontWeight.w900,
                                color: Colors.white)),
                      ),
                    );
                  }).toList(),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
 
// ===================== قصاصات الاحتفال =====================
class Confetti extends StatefulWidget {
  const Confetti({super.key});
  @override
  State<Confetti> createState() => _ConfettiState();
}
 
class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))
        ..repeat();
  final xs = List<double>.generate(24, (_) => _r.nextDouble());
  final ph = List<double>.generate(24, (_) => _r.nextDouble());
  static const em = ['🎉', '⭐', '🎈', '✨', '🌟', '🎊'];
 
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: LayoutBuilder(
          builder: (context, box) => AnimatedBuilder(
            animation: c,
            builder: (_, __) => Stack(
              children: [
                for (var i = 0; i < 24; i++)
                  Positioned(
                    left: xs[i] * (box.maxWidth - 30),
                    top: ((c.value + ph[i]) % 1.0) * (box.maxHeight + 40) - 40,
                    child: Text(em[i % em.length],
                        style: const TextStyle(fontSize: 26)),
                  ),
              ],
            ),
          ),
        ),
      );
}
 
class ConfettiBg extends StatelessWidget {
  final Widget child;
  const ConfettiBg({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Bg(
      child:
          Stack(children: [const Positioned.fill(child: Confetti()), child]));
}
 
// ===================== قفل الوالدين والإعدادات =====================
Future<void> openSettings(BuildContext context) async {
  final a = 3 + _r.nextInt(6), b = 3 + _r.nextInt(6);
  final ctl = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (dc) => AlertDialog(
      title: const Text('للكبار فقط 🔒'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('كم ناتج $a + $b ؟', style: const TextStyle(fontSize: 22)),
          TextField(
              controller: ctl,
              keyboardType: TextInputType.number,
              autofocus: true),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(dc, false),
            child: const Text('إلغاء')),
        ElevatedButton(
            onPressed: () => Navigator.pop(dc, ctl.text.trim() == '${a + b}'),
            child: const Text('تأكيد')),
      ],
    ),
  );
  if (ok == true && context.mounted) go(context, const SettingsPage());
}
 
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
 
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            backgroundColor: bgTop,
            centerTitle: true,
            title: const Text('الإعدادات')),
        body: Bg(
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const _NameField(),
                const SizedBox(height: 12),
                ValueListenableBuilder<bool>(
                  valueListenable: soundOn,
                  builder: (_, v, __) => SwitchListTile(
                    value: v,
                    title: const Text('الصوت',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                    onChanged: (x) {
                      soundOn.value = x;
                      if (!x) stopSay();
                      saveSettings();
                    },
                  ),
                ),
                const SizedBox(height: 12),
                const Text('سرعة النطق',
                    style:
                        TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ValueListenableBuilder<double>(
                  valueListenable: speechRate,
                  builder: (_, v, __) => Slider(
                    value: v,
                    min: 0.25,
                    max: 0.6,
                    divisions: 7,
                    label: v.toStringAsFixed(2),
                    onChanged: (x) => speechRate.value = x,
                    onChangeEnd: (x) async {
                      try {
                        await _tts.setSpeechRate(x);
                      } catch (_) {}
                      saveSettings();
                      say('أَحْسَنْتَ يَا بَطَل');
                    },
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    stars.value = 0;
                    try {
                      final p = await SharedPreferences.getInstance();
                      await p.setInt('stars', 0);
                    } catch (_) {}
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('تصفير النجوم', style: TextStyle(fontSize: 20)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
 
 
// ==================================================================
// ===================== ألعاب وميزات جديدة ==========================
// ==================================================================
 
// ---------- أول حرف ----------
class FirstLetterPage extends StatelessWidget {
  const FirstLetterPage({super.key});
 
  @override
  Widget build(BuildContext context) => QuizShell(
        title: 'أول حرف',
        make: () {
          final all = [...letterItems]..shuffle(_r);
          final opts = all.take(3).toList();
          final t = opts[_r.nextInt(3)];
          final w = t.say.split('،').last.trim();
          return Q(
            'بِمَاذَا تَبْدَأُ كَلِمَةُ $w؟',
            'اختاري الحرف الأول من الكلمة',
            Text(t.pic, style: const TextStyle(fontSize: 100)),
            opts.map((o) => o.sym).toList(),
            opts.indexOf(t),
          );
        },
      );
}
 
// ---------- ظلّ الصورة ----------
class ShadowPage extends StatelessWidget {
  const ShadowPage({super.key});
 
  @override
  Widget build(BuildContext context) => QuizShell(
        title: 'ظلّ الصورة',
        make: () {
          final all = [...animalItems, ...vehicleItems]..shuffle(_r);
          final opts = all.take(3).toList();
          final t = opts[_r.nextInt(3)];
          return Q(
            'مَا هَذَا الظِّلّ؟',
            'ما صاحب هذا الظل؟',
            ColorFiltered(
              colorFilter:
                  const ColorFilter.mode(Colors.black87, BlendMode.srcIn),
              child: Text(t.pic, style: const TextStyle(fontSize: 110)),
            ),
            opts.map((o) => o.pic).toList(),
            opts.indexOf(t),
          );
        },
      );
}
 
// ---------- أكمل النمط ----------
class PatternPage extends StatelessWidget {
  const PatternPage({super.key});
 
  @override
  Widget build(BuildContext context) => QuizShell(
        title: 'أكمل النمط',
        make: () {
          final pool = ['🍎', '🍌', '🍇', '🐶', '🐱', '⭐', '🌸', '🚗']
            ..shuffle(_r);
          final a = pool[0], b = pool[1], c = pool[2];
          final seq = _r.nextBool() ? [a, b, a, b, a] : [a, a, b, a, a];
          final opts = [b, a, c]..shuffle(_r);
          return Q(
            'مَا الشَّكْلُ التَّالِي؟',
            'ما الشكل الذي يكمل النمط؟',
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final e in seq)
                  Text(e, style: const TextStyle(fontSize: 44)),
                const Text('❓', style: TextStyle(fontSize: 44)),
              ],
            ),
            opts,
            opts.indexOf(b),
          );
        },
      );
}
 
// ---------- الأكبر والأصغر ----------
class BiggerPage extends StatelessWidget {
  const BiggerPage({super.key});
 
  @override
  Widget build(BuildContext context) => QuizShell(
        title: 'الأكبر والأصغر',
        make: () {
          final nums = List.generate(10, (i) => i + 1)..shuffle(_r);
          final three = nums.take(3).toList();
          final big = _r.nextBool();
          final target = big ? three.reduce(max) : three.reduce(min);
          return Q(
            big ? 'اِخْتَرِ الرَّقْمَ الْأَكْبَر' : 'اِخْتَرِ الرَّقْمَ الْأَصْغَر',
            big ? 'اختاري الرقم الأكبر' : 'اختاري الرقم الأصغر',
            Text(big ? '🐘 الأكبر' : '🐭 الأصغر',
                style:
                    const TextStyle(fontSize: 50, fontWeight: FontWeight.bold)),
            three.map((v) => _numSyms[v - 1]).toList(),
            three.indexOf(target),
          );
        },
      );
}
 
// ---------- ذاكرة الحروف (حرف + صورته) ----------
class _MCard {
  final Item item;
  final bool isLetter;
  _MCard(this.item, this.isLetter);
}
 
class LetterMemoryPage extends StatefulWidget {
  const LetterMemoryPage({super.key});
  @override
  State<LetterMemoryPage> createState() => _LetterMemoryPageState();
}
 
class _LetterMemoryPageState extends State<LetterMemoryPage> {
  int pairs = 3, moves = 0;
  late List<_MCard> cards;
  late List<bool> open, done;
  int? first;
  bool busy = false, won = false;
 
  @override
  void initState() {
    super.initState();
    deal();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) say('طَابِقِ الْحَرْفَ مَعَ صُورَتِه');
    });
  }
 
  @override
  void dispose() {
    stopSay();
    super.dispose();
  }
 
  void deal() {
    final pool = [...letterItems]..shuffle(_r);
    final chosen = pool.take(pairs).toList();
    cards = [
      for (final c in chosen) _MCard(c, true),
      for (final c in chosen) _MCard(c, false),
    ]..shuffle(_r);
    open = List.filled(cards.length, false);
    done = List.filled(cards.length, false);
    first = null;
    busy = false;
    moves = 0;
  }
 
  Future<void> tap(int i) async {
    if (busy || open[i] || done[i]) return;
    setState(() => open[i] = true);
    final c = cards[i];
    say(c.isLetter ? c.item.say.split('،').first : c.item.say.split('،').last);
    if (first == null) {
      first = i;
      return;
    }
    final a = first!;
    first = null;
    moves++;
    if (cards[a].item == c.item && cards[a].isLetter != c.isLetter) {
      setState(() {
        done[a] = true;
        done[i] = true;
      });
      if (done.every((d) => d)) {
        addStar();
        say('أَحْسَنْتَ يَا بَطَل');
        await Future.delayed(const Duration(milliseconds: 1500));
        if (!mounted) return;
        setState(() => won = true);
      } else {
        say('أَحْسَنْتَ');
      }
    } else {
      busy = true;
      await Future.delayed(const Duration(milliseconds: 1100));
      if (!mounted) return;
      setState(() {
        open[a] = false;
        open[i] = false;
        busy = false;
      });
    }
  }
 
  Widget cardTile(int i) {
    final shown = open[i] || done[i];
    final c = cards[i];
    return GestureDetector(
      onTap: () => tap(i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: done[i]
              ? Colors.green.shade100
              : shown
                  ? Colors.white
                  : palette[i % palette.length].shade300,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
              color: done[i] ? Colors.green : Colors.white, width: 4),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: .1),
                blurRadius: 8,
                offset: const Offset(0, 4))
          ],
        ),
        child: shown
            ? Padding(
                padding: const EdgeInsets.all(10),
                child: FittedBox(
                  child: c.isLetter
                      ? Text(c.item.sym,
                          style: TextStyle(
                              fontSize: 70,
                              fontWeight: FontWeight.w900,
                              color: Colors.deepPurple.shade400))
                      : Text(c.item.pic, style: const TextStyle(fontSize: 60)),
                ),
              )
            : const Text('❓', style: TextStyle(fontSize: 44)),
      ),
    );
  }
 
  @override
  Widget build(BuildContext context) {
    if (won) {
      return ResultView(
        score: pairs,
        total: pairs,
        line: 'أنهيت اللعبة في $moves محاولة ⭐',
        againText: 'مستوى أصعب',
        again: () {
          setState(() {
            won = false;
            if (pairs < 6) pairs++;
            deal();
          });
        },
      );
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bgTop,
        centerTitle: true,
        title: const Text('ذاكرة الحروف'),
        actions: [starChip()],
      ),
      body: Bg(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 8),
              const Text('طابقي الحرف مع صورته 🃏',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 3,
                  padding: const EdgeInsets.all(18),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: List.generate(cards.length, cardTile),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
 
// ---------- لوحة الرسم الحر ----------
class PaintStroke {
  final Color color;
  final double width;
  final List<Offset> pts;
  PaintStroke(this.color, this.width, this.pts);
}
 
class PaintPainter extends CustomPainter {
  final List<PaintStroke> strokes;
  PaintPainter(this.strokes);
 
  @override
  void paint(Canvas canvas, Size size) {
    for (final s in strokes) {
      if (s.pts.length == 1) {
        canvas.drawCircle(s.pts.first, s.width / 2, Paint()..color = s.color);
        continue;
      }
      final path = Path()..moveTo(s.pts.first.dx, s.pts.first.dy);
      for (final o in s.pts.skip(1)) {
        path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = s.color
          ..strokeWidth = s.width
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }
 
  @override
  bool shouldRepaint(covariant PaintPainter old) => true;
}
 
class PaintPage extends StatefulWidget {
  const PaintPage({super.key});
  @override
  State<PaintPage> createState() => _PaintPageState();
}
 
class _PaintPageState extends State<PaintPage> {
  final List<PaintStroke> strokes = [];
  Color cur = Colors.red;
  double w = 16;
  static const colors = <Color>[
    Colors.red,
    Colors.orange,
    Colors.amber,
    Colors.green,
    Colors.blue,
    Colors.purple,
    Colors.pink,
    Colors.brown,
    Colors.black,
    Colors.white,
  ];
 
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) say('اِرْسُمْ مَا تُحِبّ');
    });
  }
 
  @override
  void dispose() {
    stopSay();
    super.dispose();
  }
 
  Widget swatch(Color c) => GestureDetector(
        onTap: () => setState(() => cur = c),
        child: Container(
          width: 36,
          height: 36,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: c,
            shape: BoxShape.circle,
            border: Border.all(
                color: cur == c ? Colors.deepPurple : Colors.grey.shade400,
                width: cur == c ? 4 : 1.5),
          ),
        ),
      );
 
  Widget sizeBtn(double v) => GestureDetector(
        onTap: () => setState(() => w = v),
        child: Container(
          width: 46,
          height: 46,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: w == v ? Colors.deepPurple.shade100 : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.deepPurple.shade200, width: 2),
          ),
          child: Container(
              width: v / 1.4,
              height: v / 1.4,
              decoration:
                  const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
        ),
      );
 
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: bgTop,
          centerTitle: true,
          title: const Text('لوحة الرسم'),
        ),
        body: Bg(
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: Colors.pink.shade200, width: 5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onPanStart: (d) => setState(() =>
                            strokes.add(PaintStroke(cur, w, [d.localPosition]))),
                        onPanUpdate: (d) =>
                            setState(() => strokes.last.pts.add(d.localPosition)),
                        child: SizedBox.expand(
                            child: CustomPaint(painter: PaintPainter(strokes))),
                      ),
                    ),
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(children: colors.map(swatch).toList()),
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 8,
                  children: [
                    sizeBtn(8),
                    sizeBtn(16),
                    sizeBtn(30),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () => setState(() => strokes.clear()),
                      child: const Text('مسح 🧽', style: TextStyle(fontSize: 18)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => setState(() {
                        if (strokes.isNotEmpty) strokes.removeLast();
                      }),
                      child: const Text('↩️', style: TextStyle(fontSize: 18)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      );
}
 
// ---------- حقل اسم الطفل (في الإعدادات) ----------
class _NameField extends StatefulWidget {
  const _NameField();
  @override
  State<_NameField> createState() => _NameFieldState();
}
 
class _NameFieldState extends State<_NameField> {
  late final TextEditingController ctl =
      TextEditingController(text: childName.value);
 
  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) => TextField(
        controller: ctl,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 22),
        decoration: const InputDecoration(
            labelText: 'اسم الطفل',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder()),
        onChanged: (v) {
          childName.value = v;
          saveSettings();
        },
      );
}
 
