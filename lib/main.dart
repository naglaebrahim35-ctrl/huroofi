import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const App());

// ===================== البيانات =====================
class Letter {
  final String l, word, emoji;
  const Letter(this.l, this.word, this.emoji);
}

const letters = [
  Letter('أ', 'أرنب', '🐰'),
  Letter('ب', 'بطة', '🦆'),
  Letter('ت', 'تفاحة', '🍎'),
  Letter('ث', 'ثعلب', '🦊'),
  Letter('ج', 'جمل', '🐫'),
  Letter('ح', 'حصان', '🐴'),
  Letter('خ', 'خروف', '🐑'),
  Letter('د', 'دجاجة', '🐔'),
  Letter('ذ', 'ذرة', '🌽'),
  Letter('ر', 'روبوت', '🤖'),
  Letter('ز', 'زرافة', '🦒'),
  Letter('س', 'سمكة', '🐟'),
  Letter('ش', 'شمس', '☀️'),
  Letter('ص', 'صاروخ', '🚀'),
  Letter('ض', 'ضفدع', '🐸'),
  Letter('ط', 'طائرة', '✈️'),
  Letter('ظ', 'ظرف', '✉️'),
  Letter('ع', 'عنب', '🍇'),
  Letter('غ', 'غزال', '🦌'),
  Letter('ف', 'فيل', '🐘'),
  Letter('ق', 'قمر', '🌙'),
  Letter('ك', 'كلب', '🐶'),
  Letter('ل', 'ليمون', '🍋'),
  Letter('م', 'موز', '🍌'),
  Letter('ن', 'نحلة', '🐝'),
  Letter('ه', 'هدية', '🎁'),
  Letter('و', 'وردة', '🌹'),
  Letter('ي', 'يد', '✋'),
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
  Medal(60, '👑', 'ملك الحروف'),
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
final stars = ValueNotifier<int>(0);
final _r = Random();

// ===================== دوال مساعدة =====================
void go(BuildContext context, Widget page) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));

void addStar() => stars.value++;

void say(String text) {
  // اربطها بـ flutter_tts عند الحاجة
}

void stopSay() {}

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
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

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
      child: child,
    ),
    child: widget.child,
  );
}

class MenuCard extends StatelessWidget {
  final String title, emoji;
  final Color color;
  final VoidCallback onTap;
  const MenuCard({
    super.key,
    required this.title,
    required this.emoji,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
        child: Material(
          color: color,
          elevation: 6,
          shadowColor: color.withValues(alpha: .5),
          borderRadius: BorderRadius.circular(32),
          child: InkWell(
            borderRadius: BorderRadius.circular(32),
            onTap: onTap,
            child: Container(
              height: 92,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 44)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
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
      borderRadius: BorderRadius.circular(30),
    ),
    child: Text(
      '⭐ $v',
      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
    ),
  ),
);

// ===================== الرئيسية =====================
class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Bg(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Bounce(
                  child: Text('🐻', style: TextStyle(fontSize: 110)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .08),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: const Text(
                    'أهلاً يا بطل! هيا نتعلّم 👋',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'حروفي',
                  style: TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w900,
                    color: Colors.deepPurple,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 14),
                MenuCard(
                  title: 'تعلّم الحروف',
                  emoji: '📖',
                  color: Colors.orange,
                  onTap: () => go(context, const LearnPage()),
                ),
                MenuCard(
                  title: 'هيا نلعب',
                  emoji: '🎈',
                  color: Colors.green,
                  onTap: () => go(context, const GamesPage()),
                ),
                MenuCard(
                  title: 'نجومي',
                  emoji: '🏅',
                  color: Colors.purple,
                  onTap: () => go(context, const RewardsPage()),
                ),
                const SizedBox(height: 8),
                starChip(),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

// ===================== تعلّم الحروف =====================
class LearnPage extends StatefulWidget {
  const LearnPage({super.key});
  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  final pc = PageController();
  int cur = 0;

  void move(int d) {
    final t = cur + d;
    if (t < 0 || t >= letters.length) return;
    pc.animateToPage(
      t,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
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
  void dispose() {
    pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = palette[cur % palette.length];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bgTop,
        centerTitle: true,
        title: const Text('تعلّم الحروف'),
      ),
      body: Bg(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
                child: LinearProgressIndicator(
                  value: (cur + 1) / letters.length,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(8),
                  color: c,
                  backgroundColor: Colors.white,
                ),
              ),
              Text(
                '${cur + 1} / ${letters.length}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: pc,
                  itemCount: letters.length,
                  onPageChanged: (i) => setState(() => cur = i),
                  itemBuilder: (_, i) => LetterCard(
                    letter: letters[i],
                    color: palette[i % palette.length],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    round(
                      Icons.arrow_back_rounded,
                      () => move(-1),
                      Colors.blueGrey,
                    ),
                    round(Icons.arrow_forward_rounded, () => move(1), c),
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

class LetterCard extends StatefulWidget {
  final Letter letter;
  final MaterialColor color;
  const LetterCard({super.key, required this.letter, required this.color});
  @override
  State<LetterCard> createState() => _LetterCardState();
}

class _LetterCardState extends State<LetterCard> {
  double scale = 1;

  Future<void> pop() async {
    say('${widget.letter.l} ${widget.letter.word}');
    setState(() => scale = 1.3);
    await Future.delayed(const Duration(milliseconds: 180));
    if (mounted) setState(() => scale = 1);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.color;
    final x = widget.letter;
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
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    x.l,
                    style: TextStyle(
                      fontSize: 150,
                      fontWeight: FontWeight.w900,
                      color: c.shade600,
                      height: 1.1,
                    ),
                  ),
                  AnimatedScale(
                    scale: scale,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.elasticOut,
                    child: Text(x.emoji, style: const TextStyle(fontSize: 100)),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: c.shade50,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      x.word,
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: c.shade800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'المسي الصورة 👆',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ===================== نجومي =====================
class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: bgTop,
      centerTitle: true,
      title: const Text('نجومي'),
    ),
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
                    child: Text('⭐', style: TextStyle(fontSize: 90)),
                  ),
                  Text(
                    '$v',
                    style: const TextStyle(
                      fontSize: 60,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (next.isEmpty)
                    const Text(
                      'أنت ملك الحروف! 👑',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else ...[
                    Text(
                      'باقي ${next.first.need - v} نجوم لتحصل على ${next.first.icon}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: (v / next.first.need).clamp(0.0, 1.0),
                      minHeight: 14,
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.amber,
                      backgroundColor: Colors.white,
                    ),
                  ],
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
                            color: got ? Colors.amber.shade100 : Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.amber.shade300,
                              width: 3,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                got ? m.icon : '🔒',
                                style: const TextStyle(fontSize: 50),
                              ),
                              Text(
                                m.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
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

// ===================== قائمة الألعاب =====================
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
                onTap: () => go(context, const PickPage(learn: false)),
              ),
              MenuCard(
                title: 'ارسم الحرف',
                emoji: '✏️',
                color: Colors.blue,
                onTap: () => go(context, const DrawPage()),
              ),
              MenuCard(
                title: 'بالونات',
                emoji: '🎈',
                color: Colors.red,
                onTap: () => go(context, const BalloonPage()),
              ),
              MenuCard(
                title: 'لعبة الذاكرة',
                emoji: '🧠',
                color: Colors.purple,
                onTap: () => go(context, const MemoryPage()),
              ),
              MenuCard(
                title: 'كم عددهم؟',
                emoji: '🔢',
                color: Colors.teal,
                onTap: () => go(context, const CountPage()),
              ),
              MenuCard(
                title: 'من المختلف؟',
                emoji: '🕵️',
                color: Colors.orange,
                onTap: () => go(context, const OddPage()),
              ),
              MenuCard(
                title: 'استمع واختر',
                emoji: '👂',
                color: Colors.indigo,
                onTap: () => go(context, const ListenPage()),
              ),
              MenuCard(
                title: 'رتّب الأرقام',
                emoji: '🧩',
                color: Colors.pink,
                onTap: () => go(context, const OrderPage()),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    ),
  );
}

// ===================== شاشة النتيجة المشتركة =====================
class ResultView extends StatelessWidget {
  final int score, total;
  final String? line;
  final String againText;
  final VoidCallback again;
  const ResultView({
    super.key,
    required this.score,
    required this.total,
    required this.again,
    this.line,
    this.againText = 'العب مرة ثانية',
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Bg(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Bounce(
                  child: Text('🏆', style: TextStyle(fontSize: 120)),
                ),
                const Text(
                  'أحسنت يا بطل!',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  line ?? 'جمعت ⭐ $score من $total',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                MenuCard(
                  title: againText,
                  emoji: '🔄',
                  color: Colors.green,
                  onTap: again,
                ),
                MenuCard(
                  title: 'الألعاب',
                  emoji: '🏠',
                  color: Colors.orange,
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

// ===================== قالب الأسئلة المشترك =====================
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
  const QuizShell({
    super.key,
    required this.title,
    required this.make,
    this.total = 8,
  });
  @override
  State<QuizShell> createState() => _QuizShellState();
}

class _QuizShellState extends State<QuizShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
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
      say('أحسنت');
      if (!missed) {
        score++;
        addStar();
      }
      await Future.delayed(const Duration(milliseconds: 1200));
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
        say('أحسنت يا بطل');
      } else {
        askLater();
      }
    } else {
      missed = true;
      say('حاول مرة ثانية');
      shake.forward(from: 0);
      await Future.delayed(const Duration(milliseconds: 900));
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
        child: child,
      ),
      child: AnimatedScale(
        scale: correct ? 1.15 : 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        child: GestureDetector(
          onTap: () => pick(i),
          child: Container(
            width: 110,
            height: 110,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: border, width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .08),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Text(
              q.opts[i],
              style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold),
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
            chosen = null;
            locked = false;
            missed = false;
            q = widget.make();
          });
          askLater();
        },
      );
    }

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
                  color: Colors.deepPurple,
                  backgroundColor: Colors.white,
                ),
                const Spacer(),
                q.top,
                const SizedBox(height: 16),
                Text(
                  q.hint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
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

// ===================== الألعاب (نسخ جاهزة للتشغيل) =====================
class PickPage extends StatelessWidget {
  final bool learn;
  const PickPage({super.key, this.learn = false});

  @override
  Widget build(BuildContext context) => QuizShell(
    title: 'اختر الصورة',
    make: () {
      final sample = ([...letters]..shuffle(_r)).take(3).toList();
      final ans = _r.nextInt(3);
      final target = sample[ans];
      return Q(
        'أين صورة حرف ${target.l}',
        'أين صورة حرف ${target.l}؟',
        Text(
          target.l,
          style: const TextStyle(
            fontSize: 110,
            fontWeight: FontWeight.w900,
            color: Colors.deepOrange,
          ),
        ),
        sample.map((e) => e.emoji).toList(),
        ans,
      );
    },
  );
}

class CountPage extends StatelessWidget {
  const CountPage({super.key});

  @override
  Widget build(BuildContext context) => QuizShell(
    title: 'كم عددهم؟',
    make: () {
      final count = 1 + _r.nextInt(5);
      final item = letters[_r.nextInt(letters.length)].emoji;
      final opts = <String>{'$count'};
      while (opts.length < 3) {
        opts.add('${1 + _r.nextInt(6)}');
      }
      final list = opts.toList()..shuffle(_r);
      return Q(
        'كم عددهم؟',
        'عدّ العناصر ثم اختر الرقم',
        Text(
          List.filled(count, item).join(' '),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 44),
        ),
        list,
        list.indexOf('$count'),
      );
    },
  );
}

class OddPage extends StatelessWidget {
  const OddPage({super.key});

  @override
  Widget build(BuildContext context) => QuizShell(
    title: 'من المختلف؟',
    make: () {
      final pool = [...letters]..shuffle(_r);
      final common = pool[0].emoji;
      final odd = pool[1].emoji;
      final ans = _r.nextInt(3);
      final opts = List.generate(3, (i) => i == ans ? odd : common);
      return Q(
        'من المختلف؟',
        'اختر الشكل المختلف',
        const Text('🕵️', style: TextStyle(fontSize: 90)),
        opts,
        ans,
      );
    },
  );
}

class ListenPage extends StatelessWidget {
  const ListenPage({super.key});

  @override
  Widget build(BuildContext context) => QuizShell(
    title: 'استمع واختر',
    make: () {
      final sample = ([...letters]..shuffle(_r)).take(3).toList();
      final ans = _r.nextInt(3);
      final target = sample[ans];
      return Q(
        'اختر حرف ${target.l}',
        'الحرف المطلوب: ${target.word}',
        const Icon(Icons.volume_up_rounded, size: 100, color: Colors.indigo),
        sample.map((e) => e.l).toList(),
        ans,
      );
    },
  );
}

class DrawPage extends StatefulWidget {
  const DrawPage({super.key});
  @override
  State<DrawPage> createState() => _DrawPageState();
}

class _DrawPageState extends State<DrawPage> {
  final List<Offset?> points = [];
  int idx = 0;

  @override
  Widget build(BuildContext context) {
    final letter = letters[idx];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bgTop,
        centerTitle: true,
        title: Text('ارسم الحرف (${letter.l})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => setState(points.clear),
          ),
        ],
      ),
      body: Bg(
        child: Column(
          children: [
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Text(
                        letter.l,
                        style: TextStyle(
                          fontSize: 220,
                          color: Colors.grey.withValues(alpha: .15),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onPanUpdate: (d) =>
                          setState(() => points.add(d.localPosition)),
                      onPanEnd: (_) => points.add(null),
                      child: CustomPaint(
                        painter: _DrawPainter(points),
                        size: Size.infinite,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: ElevatedButton(
                onPressed: () {
                  addStar();
                  setState(() {
                    points.clear();
                    idx = (idx + 1) % letters.length;
                  });
                },
                child: const Text('أحسنت! الحرف التالي ⭐'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawPainter extends CustomPainter {
  final List<Offset?> pts;
  _DrawPainter(this.pts);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.deepPurple
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < pts.length - 1; i++) {
      if (pts[i] != null && pts[i + 1] != null) {
        canvas.drawLine(pts[i]!, pts[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DrawPainter oldDelegate) => true;
}

class BalloonPage extends StatefulWidget {
  const BalloonPage({super.key});
  @override
  State<BalloonPage> createState() => _BalloonPageState();
}

class _BalloonPageState extends State<BalloonPage> {
  late Letter target = letters[_r.nextInt(letters.length)];
  late List<Letter> balloons = _gen();

  List<Letter> _gen() {
    final list = ([...letters]..shuffle(_r)).take(5).toList();
    if (!list.contains(target)) list[0] = target;
    list.shuffle(_r);
    return list;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: bgTop,
      centerTitle: true,
      title: Text('فرقع بالون حرف ${target.l}'),
      actions: [starChip()],
    ),
    body: Bg(
      child: Center(
        child: Wrap(
          spacing: 16,
          runSpacing: 16,
          children: balloons.map((b) {
            return GestureDetector(
              onTap: () {
                if (b == target) {
                  addStar();
                  setState(() {
                    target = letters[_r.nextInt(letters.length)];
                    balloons = _gen();
                  });
                }
              },
              child: CircleAvatar(
                radius: 44,
                backgroundColor: Colors.redAccent,
                child: Text(
                  b.l,
                  style: const TextStyle(
                    fontSize: 34,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    ),
  );
}

class MemoryPage extends StatefulWidget {
  const MemoryPage({super.key});
  @override
  State<MemoryPage> createState() => _MemoryPageState();
}

class _MemoryPageState extends State<MemoryPage> {
  late List<String> cards;
  late List<bool> revealed;
  int? first;

  @override
  void initState() {
    super.initState();
    final pick = ([
      ...letters,
    ]..shuffle(_r)).take(4).map((e) => e.emoji).toList();
    cards = [...pick, ...pick]..shuffle(_r);
    revealed = List.filled(cards.length, false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: bgTop,
      centerTitle: true,
      title: const Text('لعبة الذاكرة'),
      actions: [starChip()],
    ),
    body: Bg(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: cards.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          itemBuilder: (_, i) => GestureDetector(
            onTap: () async {
              if (revealed[i]) return;
              setState(() => revealed[i] = true);
              if (first == null) {
                first = i;
              } else {
                final prev = first!;
                first = null;
                if (cards[prev] == cards[i]) {
                  addStar();
                } else {
                  await Future.delayed(const Duration(milliseconds: 600));
                  if (mounted) {
                    setState(() {
                      revealed[prev] = false;
                      revealed[i] = false;
                    });
                  }
                }
              }
            },
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: revealed[i] ? Colors.white : Colors.deepPurple,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                revealed[i] ? cards[i] : '❓',
                style: const TextStyle(fontSize: 34),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});
  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final List<int> nums = [3, 1, 4, 2];

  @override
  Widget build(BuildContext context) {
    final sorted = ([
      ...nums,
    ]..sort()).asMap().entries.every((e) => e.value == nums[e.key]);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bgTop,
        centerTitle: true,
        title: const Text('رتّب الأرقام'),
        actions: [starChip()],
      ),
      body: Bg(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                sorted
                    ? 'ممتاز! الترتيب صحيح 🎉'
                    : 'اسحب الأرقام لترتيبها من 1 إلى 4',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 320,
                width: 260,
                child: ReorderableListView(
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) newIndex--;
                      final item = nums.removeAt(oldIndex);
                      nums.insert(newIndex, item);
                    });
                    final nowSorted = ([...nums]..sort()).asMap().entries.every(
                      (e) => e.value == nums[e.key],
                    );
                    if (nowSorted) addStar();
                  },
                  children: [
                    for (final n in nums)
                      Card(
                        key: ValueKey(n),
                        child: ListTile(
                          title: Center(
                            child: Text(
                              '$n',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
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
