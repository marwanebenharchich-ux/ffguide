// ============================================================
//  قبل ما تشغل، كتب هاد السطر مرة وحدة فالـ Terminal ديال المشروع:
//  flutter pub add image_picker http shared_preferences
// ============================================================

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  appLang = prefs.getString('lang') ?? 'ar';
  runApp(const FFGuideApp());
}

// ============================================================
//  التطبيق + الثيم (خلفية ملونة، ماشي سوداء)
// ============================================================

class FFGuideApp extends StatelessWidget {
  const FFGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FF Esports',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        scaffoldBackgroundColor: Colors.transparent,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      builder: (context, child) => GradientBg(child: child!),
      home: const WelcomeScreen(),
    );
  }
}

class GradientBg extends StatelessWidget {
  final Widget child;
  const GradientBg({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF8A00), Color(0xFFE52E71), Color(0xFF6A11CB)],
        ),
      ),
      child: child,
    );
  }
}

// ============================================================
//  المعطيات (DATA): هنا كتبدل وتزيد
// ============================================================

class Character {
  final String ability;
  final String desc;
  const Character(this.ability, this.desc);
}

// لزيادة شخصية: 'الاسم': Character('اسم القدرة', 'الشرح'),
const Map<String, Character> characters = {
  'Alok': Character('Drop the Beat', 'كيصاوب هالة حواليه كتعالج وتزيد السرعة للفريق.'),
  'Chrono': Character('Time Turner', 'كيصاوب درع كيحمي من الضربات وكيعطي سرعة.'),
  'Kelly': Character('Dash', 'قدرة سلبية كتزيد السرعة فالجري.'),
  'Moco': Character('Hacker\'s Eye', 'كتعلم العدو اللي كتصيبو باش الفريق كامل يشوفو.'),
  'Hayato': Character('Bushido', 'كل ما نقص الدم ديالك كتزيد قدرتك على اختراق الدرع.'),
  'Laura': Character('Sharp Shooter', 'كتزيد الدقة فاش كتستعمل المنظار.'),
  'Jota': Character('Sustained Raids', 'كترجع ليك الصحة بعد القتل بالـ SMG ولا الشوتڭن.'),
  'Rafael': Character('Dead Silent', 'كيعطيك التخفي فالمعارك البعيدة.'),
  'K': Character('Master of All', 'كيقدر يبدل بين مود الدعم والهجوم.'),
  'A124': Character('Thrill of Battle', 'كيحول الطاقة (EP) إلى صحة (HP).'),
  'Wukong': Character('Camouflage', 'كيتحول لشجيرة باش يتخبى.'),
  'Skyler': Character('Riptide Rhythm', 'كتكسر حيوط الجلو وكتعطي صحة.'),
  'Maxim': Character('Gluttony', 'قدرة سلبية كتخليك تستعمل الأكل والدوا أسرع.'),
  'Xayne': Character('Xtreme Encounter', 'كيعطيك صحة مؤقتة ويزيد الضرر على الدروع وحيوط الجلو.'),
  'Dimitri': Character('Healing Heartbeat', 'كيصاوب منطقة علاج، وكيعاون المصاب يقوم بوحدو.'),
  'Clu': Character('Tracing Steps', 'كيعاون الفريق على تتبع مواقع العدو.'),
  'Shirou': Character('Damage Delivered', 'كيعلم العدو اللي كيضربو باش تتبعو.'),
  'Alvaro': Character('Art of Demolition', 'كيزيد فضرر ومدى القنابل والأسلحة المتفجرة.'),
  'Thiva': Character('Vital Vibes', 'كينوض صاحبو بسرعة، واللي تنوض كيرجع ليه الدم.'),
  'Olivia': Character('Healing Touch', 'اللي كتنوضو كينوض بدم زايد.'),
  'Kapella': Character('Healing Song', 'كتزيد فمفعول العلاج وكتنقص نزيف الصحاب الطايحين.'),
};

// الشخصيات Active: فاللعبة كتقدر دير وحدة غير منهم. الباقي كاملين Passive.
const Set<String> activeSkills = {
  'Alok', 'Chrono', 'K', 'A124', 'Wukong', 'Skyler', 'Xayne', 'Dimitri', 'Clu',
};

String skillType(String name) =>
    activeSkills.contains(name) ? 'Active' : 'Passive';

class PlayStyle {
  final String name;
  final String proDesc; // للاعب Esport
  final String casualDesc; // للاعب عادي
  final IconData icon;
  final List<String> squad; // خاصهم يكونو فاللائحة characters
  final String why;
  const PlayStyle(
      this.name, this.proDesc, this.casualDesc, this.icon, this.squad, this.why);
}

const String comboNote =
    'هاد التركيبات مأخوذة من أدلة 2026 المنشورة، وماشي من بيانات رسمية '
    'ديال بطولة العالم. شوف اللعبة وتأكد منها قبل ما تعتمد عليها.';

const List<PlayStyle> styles = [
  PlayStyle(
    'Rusher',
    'هجوم أمامي وضغط على العدو',
    'كنحب نهجم بسرعة',
    Icons.flash_on,
    ['Alok', 'Jota', 'Hayato', 'Kelly'],
    'علاج وسرعة، رجوع الصحة بعد القتل، وقوة أكبر فاش ينقص الدم.',
  ),
  PlayStyle(
    'Sniper',
    'قنص ودعم من بعيد',
    'كنحب نقنص من بعيد',
    Icons.gps_fixed,
    ['Wukong', 'Moco', 'Rafael', 'Shirou'],
    'تخبي، تعليم الأهداف، ورصاص صامت من بعيد.',
  ),
  PlayStyle(
    'Support',
    'علاج ودعم الفريق',
    'كنحب نعاون الفريق',
    Icons.favorite,
    ['Alok', 'Moco', 'Maxim', 'Kapella'],
    'علاج جماعي، استعمال سريع للدوا، ومعلومات على العدو.',
  ),
  PlayStyle(
    'Bomber',
    'خبير القنابل: كتخرج العدو من التغطية',
    'كنحب نلعب بالقنابل',
    Icons.local_fire_department,
    ['K', 'Alvaro', 'Moco', 'Kelly'],
    'قنابل أقوى، معلومات على بلاصة العدو، صحة، وسرعة باش تبدل البلاصة.',
  ),
  PlayStyle(
    'Reviver',
    'كتنوض الصحاب وكترجعهم للماتش',
    'كنحب ننوض صحابي',
    Icons.medical_services,
    ['Dimitri', 'Thiva', 'Olivia', 'Kapella'],
    'إنعاش سريع، دم زايد لصاحبك فاش ينوض، وعلاج. وإلا مات، خود بطاقتو وسير رجعو من ماكينة الإنعاش.',
  ),
  PlayStyle(
    'Ranked',
    'تركيبة لمود Ranked',
    'كنلعب Ranked',
    Icons.emoji_events,
    ['Alok', 'Jota', 'Moco', 'Kelly'],
    'علاج، سرعة، رجوع الصحة، ومعلومات على العدو.',
  ),
  PlayStyle(
    'Clash Squad',
    'تركيبة لمود Clash Squad',
    'كنلعب Clash Squad',
    Icons.shield,
    ['Chrono', 'Jota', 'Hayato', 'Kelly'],
    'حماية، رجوع الصحة، سرعة، وقوة فالمعارك الصعبة.',
  ),
];

// شنو كيبان للاعب Esport، وشنو كيبان للاعب العادي
const List<String> proRoles = [
  'Rusher', 'Sniper', 'Support', 'Bomber', 'Reviver', 'Clash Squad',
];
const List<String> casualRoles = ['Ranked', 'Clash Squad', 'Reviver'];

List<PlayStyle> stylesFor(bool isPro) => (isPro ? proRoles : casualRoles)
    .map((n) => styles.firstWhere((s) => s.name == n))
    .toList();

// ----- الأسلحة -----

class Weapon {
  final String name;
  final String type;
  final int damage;
  final int rateOfFire;
  final int range;
  final int reload;
  final int magazine;
  final int accuracy;
  final String tip;
  const Weapon(this.name, this.type, this.damage, this.rateOfFire, this.range,
      this.reload, this.magazine, this.accuracy, this.tip);
}

// الأرقام تقريبية وكتبدل مع التحديثات. تأكد منها من اللعبة.
const List<Weapon> weapons = [
  Weapon('AWM', 'Sniper', 90, 27, 91, 34, 5, 90,
      'أقوى سنايبر: ضرر ودقة ومدى كبار، ولكن التحميل بطيء.'),
  Weapon('Kar98k', 'Sniper', 90, 27, 84, 55, 5, 90,
      'قريب من AWM فالضرر والدقة، ومداه أقل شوية.'),
  Weapon('M82B', 'Sniper', 90, 27, 85, 41, 8, 90,
      'سنايبر بخزنة أكبر (8 رصاصات).'),
  Weapon('SPAS12', 'Shotgun', 97, 42, 15, 34, 5, 10,
      'ضرر كبير فالقريب بزاف، وما كيفيدش من بعيد.'),
  Weapon('M1887', 'Shotgun', 100, 40, 14, 55, 2, 10,
      'رصاصتين غير: ضرر عالي، ولكن كتخسر إلا ما صبتيش.'),
  Weapon('Thompson', 'SMG', 50, 77, 33, 48, 42, 42,
      'سريع وخزنة كبيرة للمعارك القريبة.'),
  Weapon('UMP', 'SMG', 49, 75, 36, 77, 48, 36,
      'تحميل سريع وخزنة كبيرة.'),
  Weapon('VSS', 'SMG', 54, 48, 82, 55, 15, 73,
      'مدى ودقة عاليين بالنسبة للـ SMG.'),
  Weapon('CG15', 'SMG', 50, 69, 71, 62, 20, 60,
      'سريع مع تحميل مزيان ومدى مقبول.'),
  Weapon('Groza', 'AR', 61, 56, 75, 48, 30, 54,
      'بندقية متوازنة: ضرر ومدى مزيانين.'),
  Weapon('AN94', 'AR', 60, 58, 55, 45, 30, 48,
      'متوسطة المدى ومتوازنة.'),
  Weapon('XM8', 'AR', 57, 60, 58, 48, 25, 58,
      'سهلة التحكم فمتوسط المدى.'),
  Weapon('M249', 'LMG', 57, 59, 79, 48, 100, 67,
      'خزنة 100 رصاصة: مزيانة للضغط المستمر.'),
];

const String statsHelp =
    'الضرر: القوة ديال كل رصاصة.\n\n'
    'سرعة الإطلاق: واش السلاح كيطلق بالزربة.\n\n'
    'المدى: المسافة اللي كيبقى فيها السلاح فعال.\n\n'
    'التحميل: شحال كياخد وقت باش يعمر.\n\n'
    'الدقة: واش الرصاص كيمشي فين صوبتي.\n\n'
    'الخزنة: شحال كتهز من رصاصة.';

// 2 = مزيان، 1 = متوسط، 0 = ضعيف
int level(int v) => v >= 70 ? 2 : (v >= 40 ? 1 : 0);
int magLevel(int v) => v >= 40 ? 2 : (v >= 15 ? 1 : 0);

const List<Color> levelColors = [Colors.red, Colors.orange, Colors.green];

// سطر ديال السلاح: كلمة و 3 خانات، بلا أرقام
Widget weaponBar(String label, int lv, List<String> words) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(flex: 3, child: Tx(label)),
        Expanded(
          flex: 4,
          child: Row(
            children: List.generate(
              3,
              (i) => Expanded(
                child: Container(
                  height: 9,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: i <= lv ? levelColors[lv] : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Tx(words[lv],
              textAlign: TextAlign.end,
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: levelColors[lv])),
        ),
      ],
    ),
  );
}

List<Widget> weaponBars(Weapon w) => [
      weaponBar('الضرر', level(w.damage), ['ناقص', 'متوسط', 'قوي']),
      weaponBar('سرعة الإطلاق', level(w.rateOfFire), ['بطيء', 'متوسط', 'سريع']),
      weaponBar('المدى', level(w.range), ['قريب', 'متوسط', 'بعيد']),
      weaponBar('التحميل', level(w.reload), ['بطيء', 'متوسط', 'سريع']),
      weaponBar('الدقة', level(w.accuracy), ['ناقصة', 'متوسطة', 'عالية']),
      weaponBar('الخزنة', magLevel(w.magazine), ['صغيرة', 'متوسطة', 'كبيرة']),
    ];

// ============================================================
//  الحساسية: القيم المرجعية (هنا كتبدل)
//  الترتيب: General, Red Dot, 2x Scope, 4x Scope, AWM Scope, Free Look
// ============================================================

// أقصى قيمة فالسلايدر
const int sensMax = 200;

// Samsung + Infinix
const Map<String, int> sensSamsungInfinix = {
  'General': 200,
  'Red Dot': 0,
  '2x Scope': 93,
  '4x Scope': 100,
  'AWM Scope': 71,
  'Free Look': 85,
};

// باقي ماركات الأندرويد (Xiaomi, Realme, OPPO, Vivo, Tecno...)
const Map<String, int> sensAndroidOther = {
  'General': 200,
  'Red Dot': 0,
  '2x Scope': 100,
  '4x Scope': 93,
  'AWM Scope': 159,
  'Free Look': 85,
};

// iPhone / iPad
const Map<String, int> sensIphone = {
  'General': 200,
  'Red Dot': 200,
  '2x Scope': 100,
  '4x Scope': 100,
  'AWM Scope': 71,
  'Free Look': 85,
};

class Phone {
  final String name;
  final Map<String, int> values;
  const Phone(this.name, this.values);
}

// كتصاوب لائحة هواتف بنفس القيم (باش تزيد هاتف جديد: زيد غير الاسم)
List<Phone> mk(Map<String, int> values, List<String> names,
    {String prefix = ''}) {
  return names.map((n) => Phone('$prefix$n', values)).toList();
}

final Map<String, List<Phone>> phoneBrands = {
  'Samsung': mk(
    sensSamsungInfinix,
    [
      'S21', 'S21+', 'S21 Ultra', 'S21 FE',
      'S22', 'S22+', 'S22 Ultra',
      'S23', 'S23+', 'S23 Ultra', 'S23 FE',
      'S24', 'S24+', 'S24 Ultra', 'S24 FE',
      'S25', 'S25+', 'S25 Ultra', 'S25 Edge', 'S25 FE',
      'S26', 'S26+', 'S26 Ultra',
      'A03', 'A04', 'A05', 'A06', 'A07',
      'A12', 'A13', 'A14', 'A15', 'A16', 'A17',
      'A22', 'A23', 'A24', 'A25', 'A26',
      'A32', 'A33', 'A34', 'A35', 'A36',
      'A42', 'A52', 'A53', 'A54', 'A55', 'A56',
      'A72', 'A73',
      'M12', 'M13', 'M14', 'M15',
      'M32', 'M33', 'M34', 'M35', 'M36',
      'M52', 'M53', 'M54', 'M55',
      'Z Flip3', 'Z Flip4', 'Z Flip5', 'Z Flip6', 'Z Flip7',
      'Z Fold3', 'Z Fold4', 'Z Fold5', 'Z Fold6', 'Z Fold7',
    ],
    prefix: 'Galaxy ',
  ),
  'Infinix': mk(
    sensSamsungInfinix,
    [
      'Hot 11', 'Hot 12', 'Hot 20', 'Hot 30', 'Hot 40', 'Hot 40 Pro',
      'Hot 50', 'Hot 50 Pro', 'Hot 60i', 'Hot 60 Pro',
      'Note 10 Pro', 'Note 11', 'Note 12', 'Note 30', 'Note 30 Pro',
      'Note 40', 'Note 40 Pro', 'Note 40 Pro+', 'Note 50', 'Note 50 Pro',
      'Zero 5G', 'Zero 30', 'Zero 40', 'Zero Ultra', 'Zero Flip',
      'GT 10 Pro', 'GT 20 Pro', 'GT 30', 'GT 30 Pro',
      'Smart 6', 'Smart 7', 'Smart 8', 'Smart 9', 'Smart 10',
    ],
    prefix: 'Infinix ',
  ),
  'iPhone': mk(
    sensIphone,
    [
      '11', '12 mini', '12', '12 Pro', '12 Pro Max',
      '13 mini', '13', '13 Pro', '13 Pro Max',
      'SE (2022)',
      '14', '14 Plus', '14 Pro', '14 Pro Max',
      '15', '15 Plus', '15 Pro', '15 Pro Max',
      '16e', '16', '16 Plus', '16 Pro', '16 Pro Max',
      '17', 'Air', '17 Pro', '17 Pro Max',
    ],
    prefix: 'iPhone ',
  ),
  'Xiaomi / Redmi / Poco': mk(sensAndroidOther, [
    'Xiaomi 11T', 'Xiaomi 12', 'Xiaomi 12T', 'Xiaomi 13', 'Xiaomi 13T',
    'Xiaomi 14', 'Xiaomi 14T', 'Xiaomi 15', 'Xiaomi 15T',
    'Redmi Note 10', 'Redmi Note 10 Pro', 'Redmi Note 11',
    'Redmi Note 11 Pro', 'Redmi Note 12', 'Redmi Note 12 Pro',
    'Redmi Note 13', 'Redmi Note 13 Pro', 'Redmi Note 13 Pro+',
    'Redmi Note 14', 'Redmi Note 14 Pro', 'Redmi Note 14 Pro+',
    'Redmi Note 15', 'Redmi Note 15 Pro',
    'Redmi 10', 'Redmi 12', 'Redmi 12C', 'Redmi 13', 'Redmi 13C',
    'Redmi 14C', 'Redmi 15C', 'Redmi A3', 'Redmi A5',
    'Poco X3 Pro', 'Poco X4 Pro', 'Poco X5', 'Poco X5 Pro', 'Poco X6',
    'Poco X6 Pro', 'Poco X7', 'Poco X7 Pro',
    'Poco F3', 'Poco F4', 'Poco F5', 'Poco F6', 'Poco F7',
    'Poco M5', 'Poco M6', 'Poco M7 Pro', 'Poco C65',
  ]),
  'Realme / OPPO / Vivo / OnePlus': mk(sensAndroidOther, [
    'Realme 8', 'Realme 9', 'Realme 10', 'Realme 11', 'Realme 12',
    'Realme 13', 'Realme 14', 'Realme GT 6',
    'Realme C21', 'Realme C25', 'Realme C30', 'Realme C33', 'Realme C35',
    'Realme C51', 'Realme C53', 'Realme C55', 'Realme C61', 'Realme C63',
    'Realme C65', 'Realme C67', 'Realme C75',
    'Realme Narzo 50', 'Realme Narzo 60', 'Realme Narzo 70 Pro',
    'OPPO Reno 6', 'OPPO Reno 7', 'OPPO Reno 8', 'OPPO Reno 10',
    'OPPO Reno 11', 'OPPO Reno 12', 'OPPO Reno 13',
    'OPPO A57', 'OPPO A58', 'OPPO A78', 'OPPO A79', 'OPPO A98',
    'OPPO Find X5', 'OPPO Find X6', 'OPPO Find X7', 'OPPO Find X8',
    'Vivo V21', 'Vivo V23', 'Vivo V25', 'Vivo V27', 'Vivo V29',
    'Vivo V30', 'Vivo V40', 'Vivo V50',
    'Vivo Y21', 'Vivo Y22', 'Vivo Y36', 'Vivo Y100',
    'iQOO 11', 'iQOO 12', 'iQOO 13', 'iQOO 15',
    'OnePlus 9', 'OnePlus 10 Pro', 'OnePlus 11', 'OnePlus 12',
    'OnePlus 13', 'OnePlus Nord 2', 'OnePlus Nord 3', 'OnePlus Nord CE 3',
  ]),
  'Tecno / Honor / Motorola / Pixel': mk(sensAndroidOther, [
    'Tecno Spark 8', 'Tecno Spark 10', 'Tecno Spark 20', 'Tecno Spark 30',
    'Tecno Spark 40', 'Tecno Camon 18', 'Tecno Camon 19',
    'Tecno Camon 20', 'Tecno Camon 30', 'Tecno Camon 40 Pro',
    'Tecno Pova 5', 'Tecno Pova 6', 'Tecno Phantom X2',
    'Honor 50', 'Honor 70', 'Honor 90', 'Honor X8', 'Honor X9',
    'Honor X9b', 'Honor Magic5 Pro', 'Honor Magic6 Pro',
    'Moto G54', 'Moto G84', 'Moto Edge 40', 'Moto Edge 50',
    'Pixel 6', 'Pixel 6 Pro', 'Pixel 7', 'Pixel 7 Pro', 'Pixel 8',
    'Pixel 8 Pro', 'Pixel 9', 'Pixel 9 Pro', 'Pixel 10', 'Pixel 10 Pro',
  ]),
  'Tablet': [
    ...mk(sensIphone, ['iPad 9', 'iPad 10', 'iPad Air', 'iPad Pro', 'iPad mini']),
    ...mk(sensSamsungInfinix,
        ['Tab A8', 'Tab A9', 'Tab S7', 'Tab S8', 'Tab S9', 'Tab S10'],
        prefix: 'Galaxy '),
  ],
};

// ============================================================
//  تحليل الحساسية ديال اللاعب (مقارنة مع القيم المرجعية)
// ============================================================

class SensItem {
  final String name;
  final int ref;
  final int mine;
  final int score;
  final String verdict;
  final String tip;
  final Color color;
  final bool ok;
  const SensItem(this.name, this.ref, this.mine, this.score, this.verdict,
      this.tip, this.color, this.ok);
}

class SensReport {
  final int score;
  final String verdict;
  final String summary;
  final List<SensItem> items;
  const SensReport(this.score, this.verdict, this.summary, this.items);
}

SensReport analyzeSens(Map<String, int> ref, Map<String, int> mine) {
  final items = <SensItem>[];
  var total = 0;
  var far = 0;

  ref.forEach((name, r) {
    final m = mine[name] ?? r;
    final diff = m - r;
    final d = diff.abs();
    final s = (100 - d).clamp(0, 100).toInt();
    total += s;

    String verdict;
    String tip;
    Color color;
    if (d <= 10) {
      verdict = 'مزيانة';
      tip = trf('قريبة بزاف من القيمة المرجعية ({0}).', [r]);
      color = Colors.green;
    } else if (diff > 0) {
      verdict = d <= 30 ? 'شوية عالية' : 'عالية بزاف';
      tip = trf('الكاميرا كتجري بسرعة وممكن تفوت الهدف. جرب تنزل حتى {0}.', [r]);
      color = d <= 30 ? Colors.orange : Colors.red;
    } else {
      verdict = d <= 30 ? 'شوية ضعيفة' : 'ضعيفة بزاف';
      tip = trf('الكاميرا بطيئة وغتصعب عليك التتبع. جرب تطلع حتى {0}.', [r]);
      color = d <= 30 ? Colors.orange : Colors.red;
    }
    if (d > 30) far++;
    items.add(SensItem(name, r, m, s, verdict, tip, color, d <= 10));
  });

  final score = (total / ref.length).round();
  final verdict = score >= 85
      ? 'حساسية ممتازة لهاد الهاتف'
      : (score >= 65
          ? 'حساسية مقبولة، تحتاج تعديلات صغيرة'
          : 'حساسية بعيدة على القيم المرجعية');
  final summary = far == 0
      ? 'ما كاين حتى إعداد بعيد بزاف على المرجع.'
      : trf('عدد الإعدادات البعيدة بزاف على المرجع: {0}. بدا بيهم.', [far]);
  return SensReport(score, verdict, summary, items);
}

Widget sensReportCard(SensReport r) {
  final color = r.score >= 85
      ? Colors.green
      : (r.score >= 65 ? Colors.orange : Colors.red);
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Tx(r.verdict,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              Tx('${r.score}/100',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color)),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: r.score / 100,
            minHeight: 10,
            color: color,
            backgroundColor: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 8),
          Tx(r.summary),
          ...r.items.map((it) => Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Tx(it.name,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold)),
                        Tx(it.verdict,
                            style: TextStyle(
                                fontWeight: FontWeight.bold, color: it.color)),
                      ],
                    ),
                    Tx(trf('نتا: {0}  •  مرجع: {1}', [it.mine, it.ref]),
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black54)),
                    if (!it.ok)
                      Tx(it.tip, style: const TextStyle(fontSize: 13)),
                  ],
                ),
              )),
          const SizedBox(height: 12),
          const Tx(
            'هادي مقارنة مع قيم مرجعية، ماشي حكم نهائي. الحساسية الأحسن هي '
            'اللي كتحس بها مريحة فـ Training Ground.',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    ),
  );
}

// ============================================================
//  عناصر مشتركة
// ============================================================

// الصورة: كتحاول تقرا assets/characters/<الاسم>.png
// وإلا ما كاينش، كتبان دائرة ملونة فيها أول حرف من الاسم
class CharAvatar extends StatelessWidget {
  final String name;
  final double radius;
  const CharAvatar(this.name, {super.key, this.radius = 24});

  static const List<Color> palette = [
    Color(0xFFE53935),
    Color(0xFF8E24AA),
    Color(0xFF1E88E5),
    Color(0xFF00897B),
    Color(0xFFF4511E),
    Color(0xFF3949AB),
  ];

  @override
  Widget build(BuildContext context) {
    final color =
        palette[name.codeUnits.fold<int>(0, (a, b) => a + b) % palette.length];
    final file = 'assets/characters/${name.toLowerCase()}.png';
    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      child: ClipOval(
        child: Image.asset(
          file,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => SizedBox(
            width: radius * 2,
            height: radius * 2,
            child: Center(
              child: Tx(
                name.substring(0, 1),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: radius,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// rate = true: كيبين ضعيف / متوسط / قوي (للأسلحة)
// max: أقصى قيمة (100 للأسلحة، 200 للحساسية)
Widget statBar(String label, int v, {bool rate = false, int max = 100}) {
  final color = !rate
      ? Colors.deepOrange
      : (v >= 70 ? Colors.green : (v >= 40 ? Colors.orange : Colors.red));
  final verdict =
      !rate ? '' : (v >= 70 ? '  • قوي' : (v >= 40 ? '  • متوسط' : '  • ضعيف'));
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Tx(label, style: const TextStyle(fontSize: 14)),
            Tx('$v$verdict',
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 3),
        LinearProgressIndicator(
          value: (v / max).clamp(0.0, 1.0).toDouble(),
          minHeight: 7,
          color: color,
          backgroundColor: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    ),
  );
}

// اللوغو: درع ذهبي بجنحين، مرسوم بالكود (ما فيه حتى حاجة من Garena)
class EmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final goldPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFF3B0), Color(0xFFFFC107), Color(0xFFE65100)],
      ).createShader(Offset.zero & size);

    // الجنحين
    for (final side in [-1.0, 1.0]) {
      for (var i = 0; i < 3; i++) {
        final y = s * (0.24 + i * 0.15);
        final reach = s * (0.50 - i * 0.05);
        canvas.drawPath(
          Path()
            ..moveTo(s / 2 + side * s * 0.24, y + s * 0.07)
            ..lineTo(s / 2 + side * reach, y - s * 0.06)
            ..lineTo(s / 2 + side * s * 0.26, y + s * 0.19)
            ..close(),
          goldPaint,
        );
      }
    }

    // الدرع
    Path shield(double k) {
      Offset p(double x, double y) =>
          Offset(s / 2 + (x - 0.5) * s * k, s / 2 + (y - 0.5) * s * k);
      final pts = [
        p(0.50, 0.02),
        p(0.84, 0.20),
        p(0.80, 0.68),
        p(0.50, 0.98),
        p(0.20, 0.68),
        p(0.16, 0.20),
      ];
      return Path()..addPolygon(pts, true);
    }

    canvas.drawShadow(shield(1), Colors.black, 8, false);
    canvas.drawPath(shield(1), goldPaint);
    canvas.drawPath(
      shield(0.86),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6A11CB), Color(0xFF2B0A57)],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 100});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: EmblemPainter(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          textDirection: TextDirection.ltr,
          children: [
            Tx(
              'FF',
              style: TextStyle(
                color: Colors.white,
                height: 1,
                fontSize: size * 0.32,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
              ),
            ),
            Tx(
              'ESPORTS',
              style: TextStyle(
                color: const Color(0xFFFFD54A),
                fontSize: size * 0.08,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// شكل هاتف بسيط (مرسوم بالكود)
class PhoneShape extends StatelessWidget {
  final double height;
  final bool tablet;
  const PhoneShape({super.key, this.height = 56, this.tablet = false});

  @override
  Widget build(BuildContext context) {
    final w = tablet ? height * 1.3 : height * 0.5;
    return Container(
      width: w,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.deepOrange, width: 3),
        borderRadius: BorderRadius.circular(height * 0.14),
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          margin: EdgeInsets.only(top: height * 0.06),
          width: w * 0.3,
          height: height * 0.04,
          decoration: BoxDecoration(
            color: Colors.deepOrange.shade200,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}

const TextStyle whiteTitle =
    TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white);
const TextStyle whiteText = TextStyle(fontSize: 16, color: Colors.white);

// ============================================================
//  الشاشة الأولى: خلفية أسطورية + لوغو المايسترو
// ============================================================

const Color gold = Color(0xFFFFD54A);

class EpicPainter extends CustomPainter {
  final Animation<double> anim;
  EpicPainter(this.anim) : super(repaint: anim);

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2B0A57),
            Color(0xFF7B1466),
            Color(0xFFD7263D),
            Color(0xFFFF8A00),
          ],
        ).createShader(rect),
    );

    // أشعة ذهبية كدور
    final c = Offset(size.width / 2, size.height * 0.28);
    final r = size.longestSide;
    const rays = 16;
    const step = 2 * math.pi / rays;
    final rayPaint = Paint()..color = const Color(0x18FFD54A);
    for (var i = 0; i < rays; i++) {
      final a = i * step + t * step;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy)
          ..lineTo(c.dx + r * math.cos(a), c.dy + r * math.sin(a))
          ..lineTo(c.dx + r * math.cos(a + step / 2),
              c.dy + r * math.sin(a + step / 2))
          ..close(),
        rayPaint,
      );
    }

    // دوائر بحال المنظار
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0x33FFFFFF);
    for (final k in [0.34, 0.48, 0.64]) {
      canvas.drawCircle(c, size.width * k, ring);
    }

    // شرارات طالعة
    final rnd = math.Random(9);
    for (var i = 0; i < 60; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = ((rnd.nextDouble() - t) % 1.0) * size.height;
      canvas.drawCircle(
        Offset(x, y),
        1 + rnd.nextDouble() * 2.5,
        Paint()..color = i.isEven ? const Color(0xCCFFD54A) : const Color(0x88FFFFFF),
      );
    }
  }

  @override
  bool shouldRepaint(covariant EpicPainter oldDelegate) => false;
}

class EpicBackground extends StatefulWidget {
  final Widget child;
  const EpicBackground({super.key, required this.child});

  @override
  State<EpicBackground> createState() => _EpicBackgroundState();
}

class _EpicBackgroundState extends State<EpicBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController anim =
      AnimationController(vsync: this, duration: const Duration(seconds: 12))
        ..repeat();

  @override
  void dispose() {
    anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: EpicPainter(anim)),
        widget.child,
      ],
    );
  }
}

// لوغو المايسترو: التصويرة ديالك على شكل base64. إلا خاوية كيبان M9
const String maestroLogoBase64 = '';

class MaestroLogo extends StatelessWidget {
  final double size;
  const MaestroLogo({super.key, this.size = 72});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [gold, Color(0xFFFF8A00)]),
        boxShadow: [BoxShadow(color: Color(0x99FFD54A), blurRadius: 18)],
      ),
      child: ClipOval(
        child: maestroLogoBase64.isNotEmpty
            ? Image.memory(base64Decode(maestroLogoBase64), fit: BoxFit.cover)
            : Container(
                color: const Color(0xFF2B0A57),
                alignment: Alignment.center,
                child: Tx(
                  'M9',
                  style: TextStyle(
                    color: gold,
                    fontSize: size * 0.36,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
      ),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  Future<void> setLang(String code) async {
    setState(() => appLang = code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', code);
  }

  void go(BuildContext context, bool pro) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => MainShell(isPro: pro)),
    );
  }

  Widget choice(BuildContext context, String title, String sub, IconData icon,
      bool pro) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Material(
        color: pro ? gold : Colors.white,
        borderRadius: BorderRadius.circular(18),
        elevation: 8,
        child: ListTile(
          onTap: () => go(context, pro),
          leading: Icon(icon, color: const Color(0xFF2B0A57), size: 32),
          title: Tx(title,
              style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2B0A57))),
          subtitle: Tx(sub, style: const TextStyle(color: Colors.black87)),
          trailing: const Icon(Icons.chevron_right, color: Color(0xFF2B0A57)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: ValueKey(appLang), // كيعاود يرسم الصفحة فاش تبدل اللغة
      body: EpicBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6,
                      runSpacing: 6,
                      children: languageNames.entries
                          .map((e) => ChoiceChip(
                                label: Tx(e.value),
                                selected: appLang == e.key,
                                onSelected: (_) => setLang(e.key),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 20),
                    const AppLogo(size: 150),
                    const SizedBox(height: 16),
                    const Tx(
                      'FF ESPORTS',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                        letterSpacing: 3,
                        color: Colors.white,
                        shadows: [
                          Shadow(color: Color(0xFFFF8A00), blurRadius: 20),
                          Shadow(color: Colors.black54, offset: Offset(2, 3)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Tx('واش نتا لاعب Esport؟',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    const SizedBox(height: 4),
                    choice(context, 'نعم، أنا لاعب Esport',
                        'اختار الـ Role ديالك', Icons.emoji_events, true),
                    choice(context, 'لا', 'Ranked ولا Clash Squad',
                        Icons.sports_esports, false),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0x66000000),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: gold, width: 1.5),
                      ),
                      child: const Row(
                        children: [
                          MaestroLogo(),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Tx('صاوبو المايسترو',
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 13)),
                                Row(
                                  children: [
                                    Icon(Icons.music_note,
                                        color: gold, size: 20),
                                    SizedBox(width: 4),
                                    Flexible(
                                      child: Tx('TikTok: المايسترو 9',
                                          style: TextStyle(
                                              color: gold,
                                              fontSize: 18,
                                              fontWeight: FontWeight.w900)),
                                    ),
                                  ],
                                ),
                                Tx('صانع محتوى Free Fire',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 13)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Tx('تطبيق غير رسمي، غير تابع لـ Garena',
                        style:
                            TextStyle(fontSize: 12, color: Colors.white)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
//  الهيكل الرئيسي: 5 تبويبات
// ============================================================

class MainShell extends StatefulWidget {
  final bool isPro;
  const MainShell({super.key, required this.isPro});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      StylesScreen(isPro: widget.isPro),
      const CharactersScreen(),
      const WeaponsScreen(),
      const SensitivityScreen(),
      SquadLabScreen(isPro: widget.isPro),
    ];
    return Scaffold(
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.groups), label: tr('التركيبات')),
          NavigationDestination(icon: const Icon(Icons.person), label: tr('الشخصيات')),
          NavigationDestination(icon: const Icon(Icons.gps_fixed), label: tr('الأسلحة')),
          NavigationDestination(icon: const Icon(Icons.tune), label: tr('الحساسية')),
          NavigationDestination(icon: const Icon(Icons.science), label: tr('المختبر')),
        ],
      ),
    );
  }
}

// ============================================================
//  اختيار الـ Role / الأسلوب
// ============================================================

class StylesScreen extends StatelessWidget {
  final bool isPro;
  const StylesScreen({super.key, required this.isPro});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Tx(isPro ? 'اختار الـ Role ديالك' : 'شنو بغيتي تلعب؟'),
        actions: [
          IconButton(
            tooltip: tr('بدل النوع'),
            icon: const Icon(Icons.swap_horiz),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const WelcomeScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: stylesFor(isPro).map((s) {
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: Colors.deepOrange,
                child: Icon(s.icon, color: Colors.white),
              ),
              title: Tx(s.name,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              subtitle: Tx(isPro ? s.proDesc : s.casualDesc),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SquadScreen(style: s)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class SquadScreen extends StatelessWidget {
  final PlayStyle style;
  const SquadScreen({super.key, required this.style});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Tx(trf('تركيبة {0}', [style.name]))),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Padding(
            padding: EdgeInsets.all(8),
            child: Tx('الشخصيات اللي خاصك تلعب بهم:', style: whiteTitle),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: Tx(style.why, style: whiteText),
          ),
          ...style.squad.map((name) {
            final c = characters[name]!;
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: CharAvatar(name, radius: 28),
                title: Tx(name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                subtitle: Tx('${c.ability}  •  ${skillType(name)}'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => CharacterDetail(name: name)),
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Tx(comboNote),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
//  الشخصيات
// ============================================================

class CharactersScreen extends StatelessWidget {
  const CharactersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final names = characters.keys.toList();
    return Scaffold(
      appBar: AppBar(title: const Tx('الشخصيات')),
      body: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: names.length,
        itemBuilder: (context, i) {
          final name = names[i];
          final c = characters[name]!;
          return Card(
            margin: const EdgeInsets.all(6),
            child: ListTile(
              leading: CharAvatar(name),
              title: Tx(name,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Tx(c.ability),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CharacterDetail(name: name)),
              ),
            ),
          );
        },
      ),
    );
  }
}

class CharacterDetail extends StatelessWidget {
  final String name;
  const CharacterDetail({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final c = characters[name]!;
    return Scaffold(
      appBar: AppBar(title: Tx(name)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CharAvatar(name, radius: 70),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Tx(trf('القدرة: {0}', [c.ability]),
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Tx(c.desc, style: const TextStyle(fontSize: 17)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
//  الأسلحة
// ============================================================

class WeaponsScreen extends StatefulWidget {
  const WeaponsScreen({super.key});

  @override
  State<WeaponsScreen> createState() => _WeaponsScreenState();
}

class _WeaponsScreenState extends State<WeaponsScreen> {
  String filter = 'الكل';

  @override
  Widget build(BuildContext context) {
    const types = ['الكل', 'Sniper', 'Shotgun', 'SMG', 'AR', 'LMG'];
    final list = filter == 'الكل'
        ? weapons
        : weapons.where((w) => w.type == filter).toList();
    return Scaffold(
      appBar: AppBar(title: const Tx('الأسلحة')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: gold,
              foregroundColor: const Color(0xFF2B0A57),
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            icon: const Icon(Icons.add_photo_alternate),
            label: const Tx('واش هاد السلاح مزيان ليا؟'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WeaponCheckScreen()),
            ),
          ),
          const SizedBox(height: 8),
          const Card(
            child: ExpansionTile(
              title: Tx('شنو كتعني هاد الصفات؟',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              children: [
                Padding(
                  padding: EdgeInsets.all(14),
                  child: Tx(statsHelp),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: types.map((t) {
              return ChoiceChip(
                label: Tx(t),
                selected: filter == t,
                onSelected: (_) => setState(() => filter = t),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          ...list.map((w) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Tx(w.name,
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                        Chip(label: Tx(w.type)),
                      ],
                    ),
                    Tx(w.tip),
                    const Divider(height: 20),
                    ...weaponBars(w),
                  ],
                ),
              ),
            );
          }),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Tx(
                'التقييم تقريبي وكيتبدل مع تحديثات اللعبة. تأكد منو فاللعبة '
                'قبل ما تعتمد عليها.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
//  واش السلاح مزيان ليا؟ (من اللائحة، ولا بسكرين شوت مع AI)
// ============================================================

// إلا Google بدلات سمية الموديل، بدلها هنا
const String aiModel = 'gemini-flash-latest';

const Map<String, String> playerTypes = {
  'One Tap': 'كيقلب على الهيد شوت برصاصة وحدة',
  'Rusher': 'كيهجم ويقرب من العدو',
  'Sniper': 'كيقنص من بعيد',
  'Support': 'كيغطي على الفريق ويعاونو',
};

// لكل أسلوب: 2 = مزيان، 1 = يمشي الحال، 0 = ما مزيانش
const Map<String, Map<String, int>> typeFit = {
  'One Tap': {'Shotgun': 2, 'Sniper': 2, 'AR': 1, 'SMG': 0, 'LMG': 0},
  'Rusher': {'Shotgun': 2, 'SMG': 2, 'AR': 1, 'LMG': 0, 'Sniper': 0},
  'Sniper': {'Sniper': 2, 'AR': 1, 'SMG': 0, 'LMG': 1, 'Shotgun': 0},
  'Support': {'LMG': 2, 'AR': 2, 'SMG': 1, 'Sniper': 1, 'Shotgun': 0},
};

class WeaponCheckScreen extends StatefulWidget {
  const WeaponCheckScreen({super.key});

  @override
  State<WeaponCheckScreen> createState() => _WeaponCheckScreenState();
}

class _WeaponCheckScreenState extends State<WeaponCheckScreen> {
  String type = 'One Tap';
  Weapon? weapon;
  XFile? shot;
  Uint8List? shotBytes;
  String? answer;
  bool loading = false;

  Future<void> pickShot() async {
    final file = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 1280, imageQuality: 80);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      shot = file;
      shotBytes = bytes;
      answer = null;
    });
  }

  Future<String?> askKey() async {
    var text = '';
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Tx('مفتاح Gemini API'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Tx(
                'صاوبو من aistudio.google.com ولصقو هنا. كيتحفظ غير فهاد الهاتف.'),
            TextField(obscureText: true, onChanged: (v) => text = v.trim()),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Tx('إلغاء')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, text),
              child: const Tx('حفظ')),
        ],
      ),
    );
  }

  Future<void> changeKey() async {
    final key = await askKey();
    if (key == null || key.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gemini_key', key);
  }

  Future<void> analyze() async {
    final prefs = await SharedPreferences.getInstance();
    if ((prefs.getString('gemini_key') ?? '').isEmpty) {
      if (!mounted) return;
      await changeKey();
    }
    final key = prefs.getString('gemini_key') ?? '';
    if (key.isEmpty || !mounted) return;

    setState(() {
      loading = true;
      answer = null;
    });

    final prompt = 'This is a screenshot from the game Free Fire. '
        'I am a $type player. Reply briefly in ${aiLanguages[appLang]}. '
        '1) Name the weapon in the picture. '
        '2) Verdict for me: good, average, or not good. '
        '3) Two or three reasons (damage, range, fire rate, accuracy) using '
        'words like strong, medium, weak, without numbers. '
        'Rely only on what is visible. If there is no clear weapon, '
        'say so and do not guess.';

    String result;
    try {
      final isPng = shot!.name.toLowerCase().endsWith('.png');
      final res = await http
          .post(
            Uri.parse('https://generativelanguage.googleapis.com/v1beta/'
                'models/$aiModel:generateContent'),
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': key,
            },
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': prompt},
                    {
                      'inline_data': {
                        'mime_type':
                            shot!.mimeType ?? (isPng ? 'image/png' : 'image/jpeg'),
                        'data': base64Encode(shotBytes!),
                      }
                    },
                  ]
                }
              ]
            }),
          )
          .timeout(const Duration(seconds: 60));

      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        final parts = data['candidates'][0]['content']['parts'] as List;
        result = parts.map((p) => p['text'] ?? '').join();
      } else if (res.statusCode == 429) {
        result = tr('وصلتي للحد ديال الطلبات. تسنى شوية وعاود.');
      } else if (res.statusCode == 400 ||
          res.statusCode == 401 ||
          res.statusCode == 403) {
        result = trf('المفتاح ولا الطلب ما تقبلش (كود {0}). تأكد من المفتاح من الزر اللي لفوق.', [res.statusCode]);
      } else {
        result = trf('وقع مشكل (كود {0}). عاود من بعد.', [res.statusCode]);
      }
    } catch (e) {
      result = tr('ما قدرتش نتصل. تأكد من الأنترنت وعاود.');
    }

    if (!mounted) return;
    setState(() {
      loading = false;
      answer = result;
    });
  }

  Widget localVerdict(Weapon w) {
    final fit = typeFit[type]![w.type] ?? 0;
    const words = ['ما مزيانش ليك', 'يمشي الحال', 'مزيان ليك'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Tx('${w.name}: ${tr(words[fit])}',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: levelColors[fit])),
            Tx(w.tip),
            const Divider(),
            ...weaponBars(w),
            const Tx('تقييم تقريبي حسب نوع السلاح وأسلوبك.',
                style: TextStyle(fontSize: 12, color: Colors.black54)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Tx('واش مزيان ليا؟'),
        actions: [
          IconButton(
              tooltip: tr('مفتاح AI'),
              icon: const Icon(Icons.key),
              onPressed: changeKey),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Tx('1) شنو نوع اللعب ديالك؟', style: whiteText),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: playerTypes.keys
                .map((t) => ChoiceChip(
                      label: Tx(t),
                      selected: type == t,
                      onSelected: loading
                          ? null
                          : (_) => setState(() {
                                type = t;
                                answer = null;
                              }),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          const Tx('2) اختار السلاح من اللائحة (بلا أنترنت):',
              style: whiteText),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: weapons
                .map((w) => ChoiceChip(
                      label: Tx(w.name),
                      selected: weapon == w,
                      onSelected: (_) => setState(() => weapon = w),
                    ))
                .toList(),
          ),
          if (weapon != null) localVerdict(weapon!),
          const SizedBox(height: 16),
          const Tx('ولا صيفط سكرين شوت ديال السلاح للـ AI:',
              style: whiteText),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: loading ? null : pickShot,
            icon: const Icon(Icons.photo_library),
            label: const Tx('اختار السكرين شوت'),
          ),
          if (shotBytes != null) ...[
            const SizedBox(height: 8),
            Image.memory(shotBytes!, height: 220, fit: BoxFit.contain),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: loading ? null : analyze,
              icon: const Icon(Icons.auto_awesome),
              label: const Tx('حلل بالـ AI'),
            ),
          ],
          if (loading)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                  child: CircularProgressIndicator(color: Colors.white)),
            ),
          if (answer != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectableText(answer!,
                        textDirection:
                            appLang == 'ar' ? TextDirection.rtl : TextDirection.ltr),
                    const SizedBox(height: 8),
                    const Tx('الـ AI يقدر يغلط. جرب السلاح فـ Training.',
                        style:
                            TextStyle(fontSize: 12, color: Colors.black54)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ============================================================
//  الحساسية
// ============================================================

class SensitivityScreen extends StatefulWidget {
  const SensitivityScreen({super.key});

  @override
  State<SensitivityScreen> createState() => _SensitivityScreenState();
}

class _SensitivityScreenState extends State<SensitivityScreen> {
  String brand = phoneBrands.keys.first;
  String query = '';

  @override
  Widget build(BuildContext context) {
    final brands = phoneBrands.keys.toList();
    final tablets = phoneBrands['Tablet']!;
    final List<Phone> list = query.isEmpty
        ? phoneBrands[brand]!
        : phoneBrands.values
            .expand((l) => l)
            .where((p) => p.name.toLowerCase().contains(query))
            .toList();
    return Scaffold(
      appBar: AppBar(title: const Tx('الحساسية')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: tr('ابحث على الهاتف ديالك...'),
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => setState(() => query = v.trim().toLowerCase()),
          ),
          const SizedBox(height: 10),
          if (query.isEmpty) ...[
            const Padding(
              padding: EdgeInsets.all(8),
              child: Tx('ولا اختار الماركة ثم الهاتف:', style: whiteText),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: brands.map((b) {
                return ChoiceChip(
                  label: Tx(b),
                  selected: brand == b,
                  onSelected: (_) => setState(() => brand = b),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
          ],
          if (list.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Tx('ما لقيت حتى هاتف بهاد السمية.'),
              ),
            ),
          ...list.map((p) {
            final isTab = tablets.contains(p);
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: PhoneShape(height: 52, tablet: isTab),
                title: Tx(p.name,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.bold)),
                subtitle: const Tx('شوف القيم وجرب حساسيتك'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PhoneSensDetail(phone: p, tablet: isTab),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Tx(
                'القيم مرجعية حسب نوع الهاتف، ماشي مجربة على كل موديل. '
                'جربها فـ Training Ground وبدلها حتى تلقى اللي كيناسبك.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PhoneSensDetail extends StatelessWidget {
  final Phone phone;
  final bool tablet;
  const PhoneSensDetail({super.key, required this.phone, this.tablet = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Tx(phone.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: PhoneShape(height: 150, tablet: tablet)),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Tx(phone.name,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Tx('القيم المرجعية:'),
                  const Divider(height: 24),
                  ...phone.values.entries
                      .map((e) => statBar(e.key, e.value, max: sensMax)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.deepOrange,
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            icon: const Icon(Icons.science),
            label: const Tx('جرب الحساسية ديالك'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SensCheckScreen(phone: phone)),
            ),
          ),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Tx('هادي قيم بداية. جربها وبدلها حسب إحساسك.'),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
//  جرب الحساسية ديالك: كتحرك السلايدرات والتطبيق كيحلل
// ============================================================

class SensCheckScreen extends StatefulWidget {
  final Phone phone;
  const SensCheckScreen({super.key, required this.phone});

  @override
  State<SensCheckScreen> createState() => _SensCheckScreenState();
}

class _SensCheckScreenState extends State<SensCheckScreen> {
  late Map<String, int> mine;
  bool touched = false;

  @override
  void initState() {
    super.initState();
    mine = Map<String, int>.from(widget.phone.values);
  }

  Widget row(String k) {
    final v = mine[k]!;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Tx(k, style: const TextStyle(fontSize: 15)),
            Tx('$v',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: v.toDouble(),
          min: 0,
          max: sensMax.toDouble(),
          divisions: sensMax,
          label: '$v',
          onChanged: (x) => setState(() {
            mine[k] = x.round();
            touched = true;
          }),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final report = analyzeSens(widget.phone.values, mine);
    return Scaffold(
      appBar: AppBar(title: const Tx('جرب الحساسية ديالك')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Tx(widget.phone.name, style: whiteTitle),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: Tx(
              'حرك السلايدرات على حسب الحساسية اللي كتلعب بها دابا:',
              style: whiteText,
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ...mine.keys.map(row),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => setState(() {
                        mine = Map<String, int>.from(widget.phone.values);
                        touched = false;
                      }),
                      icon: const Icon(Icons.refresh),
                      label: const Tx('رجع للقيم المرجعية'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (!touched)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Tx('حرك شي سلايدر باش نحللو ليك الحساسية.'),
              ),
            )
          else
            sensReportCard(report),
        ],
      ),
    );
  }
}

// ============================================================
//  المختبر: اللاعب كيختار شخصيات و Role وكيجيه تحليل
// ============================================================

const Map<String, String> tagLabels = {
  'heal': 'علاج',
  'speed': 'سرعة',
  'info': 'معلومات على العدو',
  'stealth': 'تخبي',
  'defense': 'حماية / درع',
  'damage': 'ضرر زايد',
  'aim': 'دقة',
  'bomb': 'قنابل',
  'revive': 'إنعاش الصحاب',
};

const Map<String, List<String>> charTags = {
  'Alok': ['heal', 'speed'],
  'Chrono': ['defense', 'speed'],
  'Kelly': ['speed'],
  'Moco': ['info'],
  'Hayato': ['damage'],
  'Laura': ['aim'],
  'Jota': ['heal'],
  'Rafael': ['stealth', 'aim'],
  'K': ['heal', 'damage'],
  'A124': ['heal'],
  'Wukong': ['stealth'],
  'Skyler': ['heal', 'damage'],
  'Maxim': ['heal'],
  'Xayne': ['damage', 'defense'],
  'Dimitri': ['heal', 'revive'],
  'Clu': ['info'],
  'Shirou': ['info', 'damage'],
  'Alvaro': ['bomb'],
  'Thiva': ['revive'],
  'Olivia': ['revive'],
  'Kapella': ['heal', 'revive'],
};

const Map<String, Map<String, int>> roleNeeds = {
  'Rusher': {'heal': 3, 'speed': 3, 'damage': 3, 'defense': 1},
  'Sniper': {'stealth': 3, 'info': 3, 'aim': 3, 'heal': 1},
  'Support': {'heal': 3, 'info': 3, 'defense': 2, 'speed': 1},
  'Clash Squad': {'defense': 3, 'heal': 3, 'damage': 2, 'speed': 1},
  'Bomber': {'bomb': 3, 'info': 3, 'heal': 2, 'speed': 1},
  'Reviver': {'revive': 3, 'heal': 3, 'info': 1, 'defense': 1},
  'Ranked': {'heal': 3, 'speed': 2, 'info': 2, 'damage': 2},
};

class SquadReport {
  final int score;
  final String verdict;
  final List<String> strengths;
  final List<String> missing;
  final List<String> redundant;
  final List<String> suggestions;
  const SquadReport(this.score, this.verdict, this.strengths, this.missing,
      this.redundant, this.suggestions);
}

SquadReport analyzeSquad(String role, List<String> picked) {
  final needs = roleNeeds[role]!;

  final counts = <String, int>{};
  for (final n in picked) {
    for (final t in charTags[n] ?? const <String>[]) {
      counts[t] = (counts[t] ?? 0) + 1;
    }
  }

  final total = needs.values.fold<int>(0, (a, b) => a + b);
  var covered = 0;
  final strengths = <String>[];
  final missingTags = <String>[];

  needs.forEach((tag, w) {
    if ((counts[tag] ?? 0) > 0) {
      covered += w;
      if (w >= 2) strengths.add(tagLabels[tag]!);
    } else if (w >= 2) {
      missingTags.add(tag);
    }
  });

  var score = (covered * 100 / total).round();

  final redundant = <String>[];
  counts.forEach((tag, c) {
    // القدرة الأساسية ديال الـ Role ما كتتحسبش زيادة
    if (c >= 3 && (needs[tag] ?? 0) < 3) {
      redundant.add(trf('{0} ({1} شخصيات بنفس القدرة)', [tr(tagLabels[tag]!), c]));
      score -= 8;
    }
  });
  score = score.clamp(0, 100).toInt();

  final scored = <MapEntry<String, int>>[];
  for (final name in characters.keys) {
    if (picked.contains(name)) continue;
    // ما نقترحوش Active ثانية
    if (activeSkills.contains(name) && picked.any(activeSkills.contains)) {
      continue;
    }
    var gain = 0;
    for (final t in charTags[name] ?? const <String>[]) {
      if (missingTags.contains(t)) gain += needs[t]!;
    }
    if (gain > 0) scored.add(MapEntry(name, gain));
  }
  scored.sort((a, b) => b.value.compareTo(a.value));
  final suggestions = scored.take(2).map((e) {
    final labels = (charTags[e.key] ?? const <String>[])
        .where(missingTags.contains)
        .map((t) => tagLabels[t]!)
        .toList();
    return trf('{0}: كيعطيك {1}', [e.key, labels.map(tr).join(' + ')]);
  }).toList();

  final verdict = score >= 80
      ? trf('تركيبة ممتازة لـ {0}', [role])
      : (score >= 55 ? 'تركيبة مزيانة ولكن ناقصها شي حاجة' : trf('تركيبة ضعيفة لـ {0}', [role]));

  return SquadReport(
    score,
    verdict,
    strengths,
    missingTags.map((t) => tagLabels[t]!).toList(),
    redundant,
    suggestions,
  );
}

class SquadLabScreen extends StatefulWidget {
  final bool isPro;
  const SquadLabScreen({super.key, required this.isPro});

  @override
  State<SquadLabScreen> createState() => _SquadLabScreenState();
}

class _SquadLabScreenState extends State<SquadLabScreen> {
  late String role = stylesFor(widget.isPro).first.name;
  final List<String> picked = [];

  @override
  Widget build(BuildContext context) {
    final report = picked.length >= 2 ? analyzeSquad(role, picked) : null;
    return Scaffold(
      appBar: AppBar(title: const Tx('المختبر')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Padding(
            padding: EdgeInsets.all(8),
            child: Tx('1) شنو الـ Role ديالك؟', style: whiteText),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: stylesFor(widget.isPro).map((s) {
              return ChoiceChip(
                label: Tx(s.name),
                selected: role == s.name,
                onSelected: (_) => setState(() => role = s.name),
              );
            }).toList(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
            child: Tx(trf('2) اختار 1 Active (⚡) و 3 Passive ({0}/4)', [picked.length]),
                style: whiteText),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: characters.keys.map((n) {
              final sel = picked.contains(n);
              return FilterChip(
                avatar: CharAvatar(n, radius: 12),
                label: Tx(activeSkills.contains(n) ? '$n ⚡' : n),
                selected: sel,
                onSelected: (v) => setState(() {
                  if (v) {
                    // Active وحدة غير: الجديدة كتعوض القديمة
                    if (activeSkills.contains(n)) {
                      picked.removeWhere(activeSkills.contains);
                    }
                    final passives = picked
                        .where((p) => !activeSkills.contains(p))
                        .length;
                    if (picked.length < 4 &&
                        (activeSkills.contains(n) || passives < 3)) {
                      picked.add(n);
                    }
                  } else {
                    picked.remove(n);
                  }
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          if (picked.isNotEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => setState(() => picked.clear()),
                icon: const Icon(Icons.refresh, color: Colors.white),
                label:
                    const Tx('مسح', style: TextStyle(color: Colors.white)),
              ),
            ),
          if (report == null)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Tx('اختار على الأقل شخصيتين باش نحللو ليك التركيبة.'),
              ),
            )
          else
            reportCard(report),
        ],
      ),
    );
  }
}

Widget reportCard(SquadReport r) {
  final color = r.score >= 80
      ? Colors.green
      : (r.score >= 55 ? Colors.orange : Colors.red);

  Widget section(String title, List<String> items, IconData icon, Color c) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: c, size: 20),
              const SizedBox(width: 6),
              Tx(title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          ...items.map((t) => Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Tx('• ${tr(t)}'),
              )),
        ],
      ),
    );
  }

  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Tx(r.verdict,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              Tx('${r.score}/100',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color)),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: r.score / 100,
            minHeight: 10,
            color: color,
            backgroundColor: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(8),
          ),
          section('نقاط القوة', r.strengths, Icons.check_circle, Colors.green),
          section('ناقصك', r.missing, Icons.warning_amber, Colors.orange),
          section('زيادة على اللزوم', r.redundant, Icons.copy, Colors.red),
          section('اقتراح', r.suggestions, Icons.lightbulb, Colors.deepOrange),
          const SizedBox(height: 12),
          const Tx(
            'التحليل مبني على وسوم صاوبتها من وصف القدرات، ماشي بيانات رسمية ولا ميتا مضمونة.',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    ),
  );
}

// ============================================================
//  اللغات: النص العربي هو المفتاح، ومن بعدو الترجمات بهاد الترتيب:
//  fr, en, pt, id, fil, zh, ko
// ============================================================

const Map<String, String> languageNames = {
  'ar': 'العربية',
  'fr': 'Français',
  'en': 'English',
  'pt': 'Português (BR)',
  'id': 'Indonesia',
  'fil': 'Filipino',
  'zh': '中文',
  'ko': '한국어',
};

const Map<String, String> aiLanguages = {
  'ar': 'Moroccan Darija written in Arabic script',
  'fr': 'French',
  'en': 'English',
  'pt': 'Brazilian Portuguese',
  'id': 'Indonesian',
  'fil': 'Filipino',
  'zh': 'Simplified Chinese',
  'ko': 'Korean',
};

String appLang = 'ar';

String tr(String text) {
  final i = languageNames.keys.toList().indexOf(appLang) - 1;
  final list = translations[text];
  return (i < 0 || list == null) ? text : list[i];
}

// للنصوص اللي فيها أرقام ولا سميات: {0} و {1}
String trf(String text, List<Object> args) {
  var out = tr(text);
  for (var i = 0; i < args.length; i++) {
    out = out.replaceAll('{$i}', '${args[i]}');
  }
  return out;
}

// بحال Text ولكن كيترجم بوحدو
class Tx extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  const Tx(this.data, {super.key, this.style, this.textAlign});

  @override
  Widget build(BuildContext context) =>
      Text(tr(data), style: style, textAlign: textAlign);
}

const Map<String, List<String>> translations = {
  'كيصاوب هالة حواليه كتعالج وتزيد السرعة للفريق.': [
    'Crée une aura qui soigne et accélère l\'équipe.',
    'Creates an aura that heals and speeds up the team.',
    'Cria uma aura que cura e acelera o time.',
    'Membuat aura yang menyembuhkan dan mempercepat tim.',
    'Gumagawa ng aura na nagpapagaling at nagpapabilis sa team.',
    '生成光环，为队友回血并加速。',
    '팀을 치료하고 속도를 높이는 오라를 생성합니다.',
  ],
  'كيصاوب درع كيحمي من الضربات وكيعطي سرعة.': [
    'Crée un bouclier qui protège et donne de la vitesse.',
    'Creates a shield that protects and adds speed.',
    'Cria um escudo que protege e dá velocidade.',
    'Membuat perisai yang melindungi dan menambah kecepatan.',
    'Gumagawa ng shield na pumoprotekta at nagpapabilis.',
    '生成护盾，提供防护和移速。',
    '보호막을 만들어 방어하고 속도를 높입니다.',
  ],
  'قدرة سلبية كتزيد السرعة فالجري.': [
    'Compétence passive qui augmente la vitesse de course.',
    'Passive skill that increases sprint speed.',
    'Habilidade passiva que aumenta a velocidade de corrida.',
    'Skill pasif yang menambah kecepatan lari.',
    'Passive skill na nagpapabilis ng takbo.',
    '被动技能，提高奔跑速度。',
    '달리기 속도를 높이는 패시브 스킬입니다.',
  ],
  'كتعلم العدو اللي كتصيبو باش الفريق كامل يشوفو.': [
    'Marque l\'ennemi touché pour toute l\'équipe.',
    'Tags enemies you hit so the whole team sees them.',
    'Marca o inimigo atingido para todo o time.',
    'Menandai musuh yang kena agar tim bisa melihatnya.',
    'Minamarkahan ang tinamaang kalaban para makita ng team.',
    '标记被命中的敌人，全队可见。',
    '맞힌 적을 표시해 팀 전체가 볼 수 있습니다.',
  ],
  'كل ما نقص الدم ديالك كتزيد قدرتك على اختراق الدرع.': [
    'Moins tu as de vie, plus tu perces l\'armure.',
    'The lower your HP, the more armor penetration you get.',
    'Quanto menos vida, mais você perfura o colete.',
    'Semakin sedikit HP, semakin tembus armor.',
    'Habang bumababa ang HP, mas tumatagos sa armor.',
    '血量越低，穿甲越强。',
    'HP가 낮을수록 방어구 관통력이 올라갑니다.',
  ],
  'كتزيد الدقة فاش كتستعمل المنظار.': [
    'Augmente la précision avec une lunette.',
    'Improves accuracy while scoped.',
    'Aumenta a precisão ao usar a mira.',
    'Menambah akurasi saat memakai scope.',
    'Mas asintado kapag naka-scope.',
    '开镜时提高精准度。',
    '스코프 사용 시 정확도가 올라갑니다.',
  ],
  'كترجع ليك الصحة بعد القتل بالـ SMG ولا الشوتڭن.': [
    'Rend de la vie après un kill au SMG ou au fusil à pompe.',
    'Restores HP after a kill with an SMG or shotgun.',
    'Recupera vida após abater com SMG ou escopeta.',
    'Memulihkan HP setelah kill dengan SMG atau shotgun.',
    'Bumabalik ang HP pagkapatay gamit SMG o shotgun.',
    '用冲锋枪或霰弹枪击杀后回血。',
    'SMG나 샷건으로 처치하면 HP가 회복됩니다.',
  ],
  'كيعطيك التخفي فالمعارك البعيدة.': [
    'Te rend discret dans les combats à distance.',
    'Keeps you hidden in long-range fights.',
    'Deixa você discreto em combates de longe.',
    'Membuatmu tersembunyi dalam pertarungan jarak jauh.',
    'Nakatago ka sa labanang malayuan.',
    '远距离交战时更隐蔽。',
    '원거리 교전에서 은밀해집니다.',
  ],
  'كيقدر يبدل بين مود الدعم والهجوم.': [
    'Bascule entre mode soutien et mode attaque.',
    'Switches between support and attack modes.',
    'Alterna entre modo suporte e ataque.',
    'Berganti antara mode support dan serang.',
    'Lumilipat sa support at attack mode.',
    '可在辅助和进攻模式间切换。',
    '지원 모드와 공격 모드를 전환합니다.',
  ],
  'كيحول الطاقة (EP) إلى صحة (HP).': [
    'Convertit l\'énergie (EP) en vie (HP).',
    'Converts energy (EP) into health (HP).',
    'Converte energia (EP) em vida (HP).',
    'Mengubah energi (EP) menjadi HP.',
    'Ginagawang HP ang EP.',
    '将能量(EP)转化为生命(HP)。',
    '에너지(EP)를 체력(HP)으로 전환합니다.',
  ],
  'كيتحول لشجيرة باش يتخبى.': [
    'Te transforme en buisson pour te cacher.',
    'Turns you into a bush to hide.',
    'Transforma você em arbusto para se esconder.',
    'Berubah jadi semak untuk bersembunyi.',
    'Nagiging halaman ka para makapagtago.',
    '变成灌木丛藏身。',
    '덤불로 변해 숨습니다.',
  ],
  'كتكسر حيوط الجلو وكتعطي صحة.': [
    'Détruit les murs Gloo et rend de la vie.',
    'Breaks Gloo Walls and restores HP.',
    'Quebra paredes de gel e recupera vida.',
    'Menghancurkan Gloo Wall dan memberi HP.',
    'Sumisira ng Gloo Wall at nagbibigay ng HP.',
    '破坏冰墙并回血。',
    '글루월을 부수고 HP를 회복합니다.',
  ],
  'قدرة سلبية كتخليك تستعمل الأكل والدوا أسرع.': [
    'Passif : utilise nourriture et soins plus vite.',
    'Passive: use food and medkits faster.',
    'Passiva: usa comida e kits mais rápido.',
    'Pasif: makan dan pakai medkit lebih cepat.',
    'Passive: mas mabilis gumamit ng pagkain at medkit.',
    '被动：更快使用食物和急救包。',
    '패시브: 음식과 구급상자를 더 빨리 사용합니다.',
  ],
  'كيعطيك صحة مؤقتة ويزيد الضرر على الدروع وحيوط الجلو.': [
    'Donne de la vie temporaire et plus de dégâts contre armures et murs Gloo.',
    'Gives temporary HP and extra damage to armor and Gloo Walls.',
    'Dá vida temporária e mais dano em coletes e paredes de gel.',
    'Memberi HP sementara dan damage lebih ke armor serta Gloo Wall.',
    'Pansamantalang HP at dagdag damage sa armor at Gloo Wall.',
    '获得临时生命，对护甲和冰墙伤害更高。',
    '임시 HP를 얻고 방어구와 글루월 피해가 증가합니다.',
  ],
  'كيصاوب منطقة علاج، وكيعاون المصاب يقوم بوحدو.': [
    'Crée une zone de soin et permet de se relever seul.',
    'Creates a healing zone; downed players can self-revive.',
    'Cria uma zona de cura e permite levantar sozinho.',
    'Membuat zona heal; yang knock bisa bangun sendiri.',
    'Healing zone; puwedeng bumangon mag-isa ang natumba.',
    '生成治疗区域，倒地者可自救。',
    '치료 구역을 만들고 쓰러진 사람이 스스로 일어납니다.',
  ],
  'كيعاون الفريق على تتبع مواقع العدو.': [
    'Aide l\'équipe à suivre la position des ennemis.',
    'Helps the team track enemy positions.',
    'Ajuda o time a rastrear os inimigos.',
    'Membantu tim melacak posisi musuh.',
    'Tumutulong masundan ang posisyon ng kalaban.',
    '帮助队伍追踪敌人位置。',
    '팀이 적 위치를 추적하도록 돕습니다.',
  ],
  'كيعلم العدو اللي كيضربو باش تتبعو.': [
    'Marque l\'ennemi qui te tire dessus.',
    'Marks the enemy who hits you.',
    'Marca o inimigo que acerta você.',
    'Menandai musuh yang menembakmu.',
    'Minamarkahan ang kalabang tumira sa iyo.',
    '标记攻击你的敌人。',
    '나를 공격한 적을 표시합니다.',
  ],
  'كيزيد فضرر ومدى القنابل والأسلحة المتفجرة.': [
    'Augmente dégâts et portée des grenades et explosifs.',
    'Boosts damage and range of grenades and explosives.',
    'Aumenta dano e alcance de granadas e explosivos.',
    'Menambah damage dan jangkauan granat serta peledak.',
    'Dagdag damage at range ng granada at pampasabog.',
    '提高手雷和爆炸武器的伤害与范围。',
    '수류탄과 폭발물의 피해와 범위가 증가합니다.',
  ],
  'كينوض صاحبو بسرعة، واللي تنوض كيرجع ليه الدم.': [
    'Relève vite les alliés et leur rend de la vie.',
    'Revives teammates faster and restores their HP.',
    'Levanta aliados mais rápido e devolve vida.',
    'Membangunkan teman lebih cepat dan memberi HP.',
    'Mas mabilis mag-revive at may dagdag HP.',
    '更快扶起队友并为其回血。',
    '팀원을 더 빨리 살리고 HP를 회복시킵니다.',
  ],
  'اللي كتنوضو كينوض بدم زايد.': [
    'L\'allié relevé revient avec plus de vie.',
    'Revived teammates get up with extra HP.',
    'O aliado revivido levanta com mais vida.',
    'Teman yang dibangunkan mendapat HP ekstra.',
    'May dagdag HP ang na-revive.',
    '被扶起的队友获得额外生命。',
    '살아난 팀원이 추가 HP를 얻습니다.',
  ],
  'كتزيد فمفعول العلاج وكتنقص نزيف الصحاب الطايحين.': [
    'Renforce les soins et ralentit le saignement des alliés au sol.',
    'Boosts healing and slows bleed-out of downed allies.',
    'Aumenta a cura e reduz o sangramento dos caídos.',
    'Menambah efek heal dan memperlambat bleeding teman.',
    'Mas malakas na heal at mas mabagal na bleed ng natumba.',
    '增强治疗并减缓倒地队友失血。',
    '치료 효과를 높이고 쓰러진 팀원의 출혈을 늦춥니다.',
  ],
  'هاد التركيبات مأخوذة من أدلة 2026 المنشورة، وماشي من بيانات رسمية ديال بطولة العالم. شوف اللعبة وتأكد منها قبل ما تعتمد عليها.': [
    'Combos tirés de guides publiés en 2026, pas de données officielles du championnat du monde. Vérifie dans le jeu.',
    'These combos come from published 2026 guides, not official World Series data. Check in game.',
    'Combos de guias publicados em 2026, não são dados oficiais do mundial. Confira no jogo.',
    'Kombo dari panduan 2026, bukan data resmi kejuaraan dunia. Cek di game.',
    'Galing sa mga gabay noong 2026, hindi opisyal na datos ng World Series. Tingnan sa laro.',
    '组合来自2026年公开攻略，并非世界赛官方数据。请在游戏中确认。',
    '2026년 공개 가이드의 조합이며 공식 월드 시리즈 자료가 아닙니다. 게임에서 확인하세요.',
  ],
  'هجوم أمامي وضغط على العدو': [
    'Attaque frontale et pression',
    'Front-line attack and pressure',
    'Ataque frontal e pressão',
    'Serangan depan dan tekanan',
    'Harapang atake at pressure',
    '正面进攻施压',
    '전방 돌격과 압박',
  ],
  'كنحب نهجم بسرعة': [
    'J\'aime foncer',
    'I like to rush',
    'Gosto de rushar',
    'Aku suka rush',
    'Mahilig akong sumugod',
    '我喜欢冲锋',
    '돌격을 좋아해요',
  ],
  'علاج وسرعة، رجوع الصحة بعد القتل، وقوة أكبر فاش ينقص الدم.': [
    'Soins, vitesse, vie après kill et plus de puissance à faible vie.',
    'Healing, speed, HP on kills and more power at low HP.',
    'Cura, velocidade, vida por abate e mais força com pouca vida.',
    'Heal, speed, HP saat kill, dan lebih kuat saat HP rendah.',
    'Heal, bilis, HP sa kill, at lakas kapag mababa ang HP.',
    '治疗、移速、击杀回血，残血更强。',
    '치료, 속도, 처치 회복, 낮은 HP에서 강화.',
  ],
  'قنص ودعم من بعيد': [
    'Sniper et soutien à distance',
    'Long-range sniping and support',
    'Sniper e suporte à distância',
    'Sniper dan support jarak jauh',
    'Sniping at support mula sa malayo',
    '远程狙击与支援',
    '원거리 저격과 지원',
  ],
  'كنحب نقنص من بعيد': [
    'J\'aime sniper de loin',
    'I like sniping from afar',
    'Gosto de atirar de longe',
    'Aku suka sniping dari jauh',
    'Mahilig akong mag-snipe',
    '我喜欢远程狙击',
    '멀리서 저격하는 게 좋아요',
  ],
  'تخبي، تعليم الأهداف، ورصاص صامت من بعيد.': [
    'Camouflage, marquage des cibles et tirs discrets.',
    'Stealth, target marking and quiet long shots.',
    'Furtividade, marcação e tiros silenciosos.',
    'Sembunyi, tandai target, tembakan senyap.',
    'Tago, pag-mark, at tahimik na putok.',
    '隐蔽、标记目标、远距离消音射击。',
    '은신, 표적 표시, 조용한 원거리 사격.',
  ],
  'علاج ودعم الفريق': [
    'Soigner et aider l\'équipe',
    'Heal and support the team',
    'Curar e ajudar o time',
    'Heal dan bantu tim',
    'Pag-heal at tulong sa team',
    '治疗并支援队伍',
    '팀 치료와 지원',
  ],
  'كنحب نعاون الفريق': [
    'J\'aime aider l\'équipe',
    'I like helping the team',
    'Gosto de ajudar o time',
    'Aku suka bantu tim',
    'Gusto kong tumulong sa team',
    '我喜欢帮助队友',
    '팀을 돕는 게 좋아요',
  ],
  'علاج جماعي، استعمال سريع للدوا، ومعلومات على العدو.': [
    'Soins de groupe, soins rapides et infos sur l\'ennemi.',
    'Team healing, fast item use and enemy info.',
    'Cura em grupo, uso rápido de itens e informação.',
    'Heal tim, pakai item cepat, info musuh.',
    'Team heal, mabilis na gamit, info sa kalaban.',
    '群体治疗、快速用药、敌人情报。',
    '팀 치료, 빠른 아이템 사용, 적 정보.',
  ],
  'خبير القنابل: كتخرج العدو من التغطية': [
    'Expert en grenades : fais sortir l\'ennemi de sa couverture',
    'Grenade expert: force enemies out of cover',
    'Mestre das granadas: tire o inimigo da cobertura',
    'Ahli granat: paksa musuh keluar dari cover',
    'Eksperto sa granada: paalisin ang kalaban sa cover',
    '手雷专家：把敌人逼出掩体',
    '수류탄 전문가: 적을 엄폐물에서 몰아내기',
  ],
  'كنحب نلعب بالقنابل': [
    'J\'aime jouer aux grenades',
    'I like playing with grenades',
    'Gosto de jogar com granadas',
    'Aku suka main granat',
    'Mahilig ako sa granada',
    '我喜欢扔雷',
    '수류탄 플레이가 좋아요',
  ],
  'قنابل أقوى، معلومات على بلاصة العدو، صحة، وسرعة باش تبدل البلاصة.': [
    'Grenades plus fortes, position ennemie, vie et vitesse pour se replacer.',
    'Stronger grenades, enemy positions, HP and speed to reposition.',
    'Granadas mais fortes, posição inimiga, vida e velocidade.',
    'Granat lebih kuat, posisi musuh, HP, dan speed.',
    'Mas malakas na granada, posisyon ng kalaban, HP at bilis.',
    '更强手雷、敌人位置、回血和转点速度。',
    '강한 수류탄, 적 위치, HP와 이동 속도.',
  ],
  'كتنوض الصحاب وكترجعهم للماتش': [
    'Relève les alliés et les ramène dans la partie',
    'Revives teammates and brings them back',
    'Levanta aliados e os traz de volta',
    'Membangunkan teman dan mengembalikan mereka',
    'Nire-revive at ibinabalik ang kakampi',
    '扶起并复活队友',
    '팀원을 살리고 복귀시키기',
  ],
  'كنحب ننوض صحابي': [
    'J\'aime relever mes amis',
    'I like reviving my friends',
    'Gosto de reviver meus amigos',
    'Aku suka revive teman',
    'Gusto kong i-revive ang mga kaibigan',
    '我喜欢救队友',
    '친구를 살리는 게 좋아요',
  ],
  'إنعاش سريع، دم زايد لصاحبك فاش ينوض، وعلاج. وإلا مات، خود بطاقتو وسير رجعو من ماكينة الإنعاش.': [
    'Réanimation rapide, bonus de vie et soins. S\'il meurt, prends sa carte et ramène-le à la machine de réanimation.',
    'Fast revive, bonus HP and healing. If they die, take their card to the revival machine.',
    'Reviver rápido, vida extra e cura. Se morrer, leve o cartão à máquina de reviver.',
    'Revive cepat, HP bonus, dan heal. Jika mati, bawa kartunya ke mesin revival.',
    'Mabilis na revive, dagdag HP at heal. Kung namatay, dalhin ang card sa revival machine.',
    '快速救援、额外生命和治疗。若队友阵亡，拿卡到复活机复活。',
    '빠른 소생, 추가 HP, 치료. 사망하면 카드를 가져가 부활 기계에서 살리세요.',
  ],
  'تركيبة لمود Ranked': [
    'Combo pour le mode classé',
    'Combo for Ranked mode',
    'Combo para o ranqueado',
    'Kombo untuk Ranked',
    'Combo para sa Ranked',
    '排位赛组合',
    '랭크전 조합',
  ],
  'كنلعب Ranked': [
    'Je joue en classé',
    'I play Ranked',
    'Jogo ranqueado',
    'Aku main Ranked',
    'Naglalaro ako ng Ranked',
    '我打排位',
    '랭크전을 해요',
  ],
  'علاج، سرعة، رجوع الصحة، ومعلومات على العدو.': [
    'Soins, vitesse, récupération de vie et infos sur l\'ennemi.',
    'Healing, speed, HP recovery and enemy info.',
    'Cura, velocidade, recuperação e informação.',
    'Heal, speed, pemulihan HP, info musuh.',
    'Heal, bilis, HP recovery at info.',
    '治疗、移速、回血和敌人情报。',
    '치료, 속도, HP 회복, 적 정보.',
  ],
  'تركيبة لمود Clash Squad': [
    'Combo pour Clash Squad',
    'Combo for Clash Squad',
    'Combo para Contra Squad',
    'Kombo untuk Clash Squad',
    'Combo para sa Clash Squad',
    '团队竞技组合',
    '클래시 스쿼드 조합',
  ],
  'كنلعب Clash Squad': [
    'Je joue en Clash Squad',
    'I play Clash Squad',
    'Jogo Contra Squad',
    'Aku main Clash Squad',
    'Naglalaro ako ng Clash Squad',
    '我打团队竞技',
    '클래시 스쿼드를 해요',
  ],
  'حماية، رجوع الصحة، سرعة، وقوة فالمعارك الصعبة.': [
    'Protection, récupération, vitesse et force dans les duels difficiles.',
    'Protection, recovery, speed and power in hard fights.',
    'Proteção, recuperação, velocidade e força.',
    'Proteksi, pemulihan, speed, dan kekuatan.',
    'Proteksyon, recovery, bilis at lakas.',
    '防护、回血、移速和残局战斗力。',
    '방어, 회복, 속도, 접전에서의 힘.',
  ],
  'أقوى سنايبر: ضرر ودقة ومدى كبار، ولكن التحميل بطيء.': [
    'Meilleur sniper : gros dégâts, précis, longue portée, mais recharge lente.',
    'Top sniper: huge damage, accuracy and range, but slow reload.',
    'Melhor sniper: muito dano, precisão e alcance, mas recarga lenta.',
    'Sniper terbaik: damage, akurasi, jarak besar, tapi reload lambat.',
    'Pinakamalakas na sniper pero mabagal mag-reload.',
    '顶级狙击：高伤害、精准、射程远，但换弹慢。',
    '최고 저격총: 강한 피해와 정확도, 긴 사거리, 느린 장전.',
  ],
  'قريب من AWM فالضرر والدقة، ومداه أقل شوية.': [
    'Proche de l\'AWM en dégâts et précision, portée un peu moindre.',
    'Close to AWM in damage and accuracy, slightly less range.',
    'Perto da AWM em dano e precisão, alcance um pouco menor.',
    'Mirip AWM, jarak sedikit lebih pendek.',
    'Halos AWM pero mas maikli ang range.',
    '伤害和精准接近AWM，射程略短。',
    'AWM과 비슷하지만 사거리가 약간 짧습니다.',
  ],
  'سنايبر بخزنة أكبر (8 رصاصات).': [
    'Sniper à grand chargeur (8 balles).',
    'Sniper with a bigger magazine (8 rounds).',
    'Sniper com pente maior (8 balas).',
    'Sniper dengan magazine lebih besar (8).',
    'Sniper na mas malaki ang magazine (8).',
    '弹匣更大的狙击枪(8发)。',
    '탄창이 큰 저격총(8발).',
  ],
  'ضرر كبير فالقريب بزاف، وما كيفيدش من بعيد.': [
    'Gros dégâts de très près, inutile de loin.',
    'Big damage up close, useless at range.',
    'Muito dano de perto, inútil de longe.',
    'Damage besar dari dekat, tak berguna dari jauh.',
    'Malakas sa malapit, walang silbi sa malayo.',
    '近距离伤害高，远距离无效。',
    '근거리에서 강하고 원거리에서는 무용지물.',
  ],
  'رصاصتين غير: ضرر عالي، ولكن كتخسر إلا ما صبتيش.': [
    'Deux balles seulement : très fort, mais risqué si tu rates.',
    'Only two shells: strong, but risky if you miss.',
    'Só duas balas: forte, mas arriscado se errar.',
    'Cuma dua peluru: kuat tapi berisiko jika meleset.',
    'Dalawang bala lang: malakas pero delikado kung sablay.',
    '仅两发：伤害高，打空就危险。',
    '두 발뿐: 강하지만 빗나가면 위험합니다.',
  ],
  'سريع وخزنة كبيرة للمعارك القريبة.': [
    'Rapide, grand chargeur, idéal de près.',
    'Fast with a big magazine for close fights.',
    'Rápida, pente grande, boa de perto.',
    'Cepat, magazine besar, untuk jarak dekat.',
    'Mabilis at malaki ang magazine, pang-malapit.',
    '射速快、弹匣大，适合近战。',
    '빠르고 탄창이 커서 근접전에 좋습니다.',
  ],
  'تحميل سريع وخزنة كبيرة.': [
    'Recharge rapide et grand chargeur.',
    'Fast reload and big magazine.',
    'Recarga rápida e pente grande.',
    'Reload cepat dan magazine besar.',
    'Mabilis mag-reload at malaki ang magazine.',
    '换弹快、弹匣大。',
    '빠른 장전과 큰 탄창.',
  ],
  'مدى ودقة عاليين بالنسبة للـ SMG.': [
    'Très bonne portée et précision pour un SMG.',
    'Great range and accuracy for an SMG.',
    'Ótimo alcance e precisão para SMG.',
    'Jarak dan akurasi tinggi untuk SMG.',
    'Mahaba ang range at asintado para sa SMG.',
    '在冲锋枪中射程和精准出色。',
    'SMG치고 사거리와 정확도가 높습니다.',
  ],
  'سريع مع تحميل مزيان ومدى مقبول.': [
    'Rapide, bonne recharge et portée correcte.',
    'Fast, good reload and decent range.',
    'Rápida, boa recarga e alcance razoável.',
    'Cepat, reload bagus, jarak cukup.',
    'Mabilis, maayos ang reload at range.',
    '射速快、换弹好、射程尚可。',
    '빠르고 장전이 좋으며 사거리는 준수합니다.',
  ],
  'بندقية متوازنة: ضرر ومدى مزيانين.': [
    'Fusil équilibré : bons dégâts et portée.',
    'Balanced rifle: good damage and range.',
    'Fuzil equilibrado: bom dano e alcance.',
    'Rifle seimbang: damage dan jarak bagus.',
    'Balanseng rifle: maayos ang damage at range.',
    '均衡步枪：伤害和射程不错。',
    '균형 잡힌 소총: 피해와 사거리가 좋습니다.',
  ],
  'متوسطة المدى ومتوازنة.': [
    'Moyenne portée, équilibré.',
    'Mid-range and balanced.',
    'Médio alcance, equilibrado.',
    'Jarak menengah dan seimbang.',
    'Pang-gitnang layo at balanse.',
    '中距离，均衡。',
    '중거리용 균형형.',
  ],
  'سهلة التحكم فمتوسط المدى.': [
    'Facile à contrôler à moyenne portée.',
    'Easy to control at mid range.',
    'Fácil de controlar a média distância.',
    'Mudah dikendalikan di jarak menengah.',
    'Madaling kontrolin sa gitnang layo.',
    '中距离易于控制。',
    '중거리에서 다루기 쉽습니다.',
  ],
  'خزنة 100 رصاصة: مزيانة للضغط المستمر.': [
    'Chargeur de 100 balles : idéal pour la pression continue.',
    '100-round magazine: great for constant pressure.',
    'Pente de 100 balas: ótimo para pressão.',
    'Magazine 100 peluru: cocok untuk menekan terus.',
    '100 bala: maganda sa tuloy-tuloy na pressure.',
    '100发弹匣：适合持续压制。',
    '100발 탄창: 지속 압박에 좋습니다.',
  ],
  'الضرر: القوة ديال كل رصاصة.\n\nسرعة الإطلاق: واش السلاح كيطلق بالزربة.\n\nالمدى: المسافة اللي كيبقى فيها السلاح فعال.\n\nالتحميل: شحال كياخد وقت باش يعمر.\n\nالدقة: واش الرصاص كيمشي فين صوبتي.\n\nالخزنة: شحال كتهز من رصاصة.': [
    'Dégâts : la force de chaque balle.\n\nCadence : la vitesse de tir.\n\nPortée : la distance d\'efficacité.\n\nRecharge : le temps pour recharger.\n\nPrécision : si les balles vont où tu vises.\n\nChargeur : le nombre de balles.',
    'Damage: power of each bullet.\n\nFire rate: how fast it shoots.\n\nRange: how far it stays effective.\n\nReload: how long reloading takes.\n\nAccuracy: whether bullets go where you aim.\n\nMagazine: how many bullets it holds.',
    'Dano: força de cada bala.\n\nCadência: rapidez dos tiros.\n\nAlcance: distância efetiva.\n\nRecarga: tempo para recarregar.\n\nPrecisão: se a bala vai onde você mira.\n\nPente: quantidade de balas.',
    'Damage: kekuatan tiap peluru.\n\nKecepatan tembak: secepat apa menembak.\n\nJarak: jangkauan efektif.\n\nReload: lama mengisi ulang.\n\nAkurasi: peluru tepat ke bidikan.\n\nMagazine: jumlah peluru.',
    'Damage: lakas ng bawat bala.\n\nFire rate: bilis ng putok.\n\nRange: layo na epektibo.\n\nReload: tagal ng pagkarga.\n\nAccuracy: tumatama sa inaasinta.\n\nMagazine: dami ng bala.',
    '伤害：每发子弹的威力。\n\n射速：开火快慢。\n\n射程：有效距离。\n\n换弹：装填耗时。\n\n精准：子弹是否打在瞄准处。\n\n弹匣：可装子弹数。',
    '피해: 총알 한 발의 위력.\n\n연사 속도: 발사 빠르기.\n\n사거리: 유효 거리.\n\n장전: 재장전 시간.\n\n정확도: 조준한 곳에 맞는 정도.\n\n탄창: 장탄 수.',
  ],
  'الضرر': [
    'Dégâts',
    'Damage',
    'Dano',
    'Damage',
    'Damage',
    '伤害',
    '피해',
  ],
  'ناقص': [
    'Faible',
    'Low',
    'Fraco',
    'Rendah',
    'Mahina',
    '低',
    '약함',
  ],
  'متوسط': [
    'Moyen',
    'Medium',
    'Médio',
    'Sedang',
    'Katamtaman',
    '中',
    '보통',
  ],
  'قوي': [
    'Fort',
    'Strong',
    'Forte',
    'Kuat',
    'Malakas',
    '强',
    '강함',
  ],
  'سرعة الإطلاق': [
    'Cadence',
    'Fire rate',
    'Cadência',
    'Kecepatan tembak',
    'Fire rate',
    '射速',
    '연사 속도',
  ],
  'بطيء': [
    'Lent',
    'Slow',
    'Lento',
    'Lambat',
    'Mabagal',
    '慢',
    '느림',
  ],
  'سريع': [
    'Rapide',
    'Fast',
    'Rápido',
    'Cepat',
    'Mabilis',
    '快',
    '빠름',
  ],
  'المدى': [
    'Portée',
    'Range',
    'Alcance',
    'Jarak',
    'Range',
    '射程',
    '사거리',
  ],
  'قريب': [
    'Courte',
    'Short',
    'Curto',
    'Dekat',
    'Malapit',
    '近',
    '근거리',
  ],
  'بعيد': [
    'Longue',
    'Long',
    'Longo',
    'Jauh',
    'Malayo',
    '远',
    '원거리',
  ],
  'التحميل': [
    'Recharge',
    'Reload',
    'Recarga',
    'Reload',
    'Reload',
    '换弹',
    '장전',
  ],
  'الدقة': [
    'Précision',
    'Accuracy',
    'Precisão',
    'Akurasi',
    'Accuracy',
    '精准',
    '정확도',
  ],
  'ناقصة': [
    'Faible',
    'Poor',
    'Baixa',
    'Rendah',
    'Mahina',
    '低',
    '낮음',
  ],
  'متوسطة': [
    'Moyenne',
    'Average',
    'Média',
    'Sedang',
    'Katamtaman',
    '中',
    '보통',
  ],
  'عالية': [
    'Haute',
    'High',
    'Alta',
    'Tinggi',
    'Mataas',
    '高',
    '높음',
  ],
  'الخزنة': [
    'Chargeur',
    'Magazine',
    'Pente',
    'Magazine',
    'Magazine',
    '弹匣',
    '탄창',
  ],
  'صغيرة': [
    'Petit',
    'Small',
    'Pequeno',
    'Kecil',
    'Maliit',
    '小',
    '작음',
  ],
  'كبيرة': [
    'Grand',
    'Big',
    'Grande',
    'Besar',
    'Malaki',
    '大',
    '큼',
  ],
  'مزيانة': [
    'Bonne',
    'Good',
    'Boa',
    'Bagus',
    'Maayos',
    '合适',
    '좋음',
  ],
  'قريبة بزاف من القيمة المرجعية ({0}).': [
    'Très proche de la valeur de référence ({0}).',
    'Very close to the reference value ({0}).',
    'Muito perto do valor de referência ({0}).',
    'Sangat dekat nilai acuan ({0}).',
    'Malapit sa reference ({0}).',
    '非常接近参考值({0})。',
    '기준값({0})에 매우 가깝습니다.',
  ],
  'شوية عالية': [
    'Un peu haute',
    'A bit high',
    'Um pouco alta',
    'Agak tinggi',
    'Medyo mataas',
    '略高',
    '약간 높음',
  ],
  'عالية بزاف': [
    'Beaucoup trop haute',
    'Too high',
    'Alta demais',
    'Terlalu tinggi',
    'Sobrang taas',
    '过高',
    '너무 높음',
  ],
  'الكاميرا كتجري بسرعة وممكن تفوت الهدف. جرب تنزل حتى {0}.': [
    'La caméra va trop vite. Essaie de descendre à {0}.',
    'Camera moves too fast. Try lowering to {0}.',
    'Câmera rápida demais. Tente baixar para {0}.',
    'Kamera terlalu cepat. Coba turunkan ke {0}.',
    'Sobrang bilis ng camera. Subukang ibaba sa {0}.',
    '镜头太快，试着降到{0}。',
    '화면이 너무 빠릅니다. {0}까지 낮춰 보세요.',
  ],
  'شوية ضعيفة': [
    'Un peu basse',
    'A bit low',
    'Um pouco baixa',
    'Agak rendah',
    'Medyo mababa',
    '略低',
    '약간 낮음',
  ],
  'ضعيفة بزاف': [
    'Beaucoup trop basse',
    'Too low',
    'Baixa demais',
    'Terlalu rendah',
    'Sobrang baba',
    '过低',
    '너무 낮음',
  ],
  'الكاميرا بطيئة وغتصعب عليك التتبع. جرب تطلع حتى {0}.': [
    'La caméra est lente. Essaie de monter à {0}.',
    'Camera is slow. Try raising to {0}.',
    'Câmera lenta. Tente subir para {0}.',
    'Kamera lambat. Coba naikkan ke {0}.',
    'Mabagal ang camera. Subukang itaas sa {0}.',
    '镜头太慢，试着提高到{0}。',
    '화면이 느립니다. {0}까지 높여 보세요.',
  ],
  'حساسية ممتازة لهاد الهاتف': [
    'Excellente sensibilité pour ce téléphone',
    'Excellent sensitivity for this phone',
    'Sensibilidade excelente para este celular',
    'Sensitivitas sangat bagus untuk HP ini',
    'Napakagandang sensitivity sa phone na ito',
    '此手机灵敏度极佳',
    '이 폰에 아주 좋은 감도',
  ],
  'حساسية مقبولة، تحتاج تعديلات صغيرة': [
    'Sensibilité correcte, petits réglages nécessaires',
    'Decent sensitivity, needs small tweaks',
    'Sensibilidade razoável, faltam ajustes',
    'Cukup bagus, perlu sedikit diubah',
    'Pwede na, kaunting ayos pa',
    '灵敏度尚可，需微调',
    '괜찮지만 약간 조정 필요',
  ],
  'حساسية بعيدة على القيم المرجعية': [
    'Sensibilité loin des valeurs de référence',
    'Far from the reference values',
    'Longe dos valores de referência',
    'Jauh dari nilai acuan',
    'Malayo sa reference',
    '与参考值差距较大',
    '기준값과 차이가 큼',
  ],
  'ما كاين حتى إعداد بعيد بزاف على المرجع.': [
    'Aucun réglage très éloigné de la référence.',
    'No setting is far from the reference.',
    'Nenhum ajuste está longe da referência.',
    'Tidak ada setelan yang jauh dari acuan.',
    'Walang setting na malayo sa reference.',
    '没有偏差很大的设置。',
    '기준에서 크게 벗어난 설정이 없습니다.',
  ],
  'عدد الإعدادات البعيدة بزاف على المرجع: {0}. بدا بيهم.': [
    'Réglages très éloignés : {0}. Commence par eux.',
    'Settings far off: {0}. Start with them.',
    'Ajustes muito distantes: {0}. Comece por eles.',
    'Setelan yang jauh: {0}. Mulai dari situ.',
    'Malayong settings: {0}. Unahin ang mga ito.',
    '偏差大的设置：{0}项，先调整它们。',
    '크게 벗어난 설정: {0}개. 먼저 조정하세요.',
  ],
  'نتا: {0}  •  مرجع: {1}': [
    'Toi : {0}  •  Réf : {1}',
    'You: {0}  •  Ref: {1}',
    'Você: {0}  •  Ref: {1}',
    'Kamu: {0}  •  Acuan: {1}',
    'Ikaw: {0}  •  Ref: {1}',
    '你的：{0}  •  参考：{1}',
    '내 값: {0}  •  기준: {1}',
  ],
  'هادي مقارنة مع قيم مرجعية، ماشي حكم نهائي. الحساسية الأحسن هي اللي كتحس بها مريحة فـ Training Ground.': [
    'Simple comparaison, pas un verdict. La meilleure sensibilité est celle où tu es à l\'aise en entraînement.',
    'A comparison, not a final verdict. The best sensitivity is what feels comfortable in Training Ground.',
    'É só uma comparação. A melhor é a confortável no treino.',
    'Hanya perbandingan. Yang terbaik adalah yang nyaman di Training.',
    'Paghahambing lang. Ang pinakamaganda ay komportable sa Training.',
    '仅供对比。训练场中最顺手的才是最好的。',
    '비교일 뿐입니다. 훈련장에서 편한 감도가 가장 좋습니다.',
  ],
  'واش نتا لاعب Esport؟': [
    'Es-tu un joueur Esport ?',
    'Are you an Esport player?',
    'Você é jogador de Esport?',
    'Apakah kamu pemain Esport?',
    'Esport player ka ba?',
    '你是电竞玩家吗？',
    'e스포츠 선수인가요?',
  ],
  'نعم، أنا لاعب Esport': [
    'Oui, je suis joueur Esport',
    'Yes, I\'m an Esport player',
    'Sim, sou jogador de Esport',
    'Ya, aku pemain Esport',
    'Oo, Esport player ako',
    '是的，我是电竞玩家',
    '네, e스포츠 선수입니다',
  ],
  'اختار الـ Role ديالك': [
    'Choisis ton rôle',
    'Choose your role',
    'Escolha sua função',
    'Pilih role kamu',
    'Piliin ang role mo',
    '选择你的定位',
    '역할을 선택하세요',
  ],
  'لا': [
    'Non',
    'No',
    'Não',
    'Tidak',
    'Hindi',
    '不是',
    '아니요',
  ],
  'Ranked ولا Clash Squad': [
    'Classé ou Clash Squad',
    'Ranked or Clash Squad',
    'Ranqueado ou Contra Squad',
    'Ranked atau Clash Squad',
    'Ranked o Clash Squad',
    '排位或团队竞技',
    '랭크 또는 클래시 스쿼드',
  ],
  'صاوبو المايسترو': [
    'Créé par El Maestro',
    'Made by El Maestro',
    'Feito por El Maestro',
    'Dibuat oleh El Maestro',
    'Gawa ni El Maestro',
    'El Maestro 制作',
    'El Maestro 제작',
  ],
  'صانع محتوى Free Fire': [
    'Créateur de contenu Free Fire',
    'Free Fire content creator',
    'Criador de conteúdo de Free Fire',
    'Kreator konten Free Fire',
    'Free Fire content creator',
    'Free Fire 内容创作者',
    'Free Fire 콘텐츠 크리에이터',
  ],
  'تطبيق غير رسمي، غير تابع لـ Garena': [
    'Application non officielle, non affiliée à Garena',
    'Unofficial app, not affiliated with Garena',
    'App não oficial, sem vínculo com a Garena',
    'Aplikasi tidak resmi, bukan bagian Garena',
    'Hindi opisyal, walang kaugnayan sa Garena',
    '非官方应用，与 Garena 无关',
    '비공식 앱이며 Garena와 무관합니다',
  ],
  'التركيبات': [
    'Combos',
    'Combos',
    'Combos',
    'Kombo',
    'Combos',
    '组合',
    '조합',
  ],
  'الشخصيات': [
    'Persos',
    'Characters',
    'Personagens',
    'Karakter',
    'Karakter',
    '角色',
    '캐릭터',
  ],
  'الأسلحة': [
    'Armes',
    'Weapons',
    'Armas',
    'Senjata',
    'Armas',
    '武器',
    '무기',
  ],
  'الحساسية': [
    'Sensi',
    'Sensitivity',
    'Sensi',
    'Sensi',
    'Sensi',
    '灵敏度',
    '감도',
  ],
  'المختبر': [
    'Labo',
    'Lab',
    'Lab',
    'Lab',
    'Lab',
    '实验室',
    '실험실',
  ],
  'شنو بغيتي تلعب؟': [
    'Que veux-tu jouer ?',
    'What do you want to play?',
    'O que quer jogar?',
    'Mau main apa?',
    'Ano ang lalaruin mo?',
    '你想玩什么？',
    '무엇을 플레이할까요?',
  ],
  'بدل النوع': [
    'Changer',
    'Switch',
    'Trocar',
    'Ganti',
    'Palitan',
    '切换',
    '변경',
  ],
  'تركيبة {0}': [
    'Combo {0}',
    '{0} combo',
    'Combo {0}',
    'Kombo {0}',
    'Combo na {0}',
    '{0} 组合',
    '{0} 조합',
  ],
  'الشخصيات اللي خاصك تلعب بهم:': [
    'Les personnages à utiliser :',
    'Characters to use:',
    'Personagens para usar:',
    'Karakter yang dipakai:',
    'Mga karakter na gagamitin:',
    '推荐角色：',
    '사용할 캐릭터:',
  ],
  'القدرة: {0}': [
    'Compétence : {0}',
    'Ability: {0}',
    'Habilidade: {0}',
    'Skill: {0}',
    'Ability: {0}',
    '技能：{0}',
    '스킬: {0}',
  ],
  'الكل': [
    'Tout',
    'All',
    'Todos',
    'Semua',
    'Lahat',
    '全部',
    '전체',
  ],
  'واش هاد السلاح مزيان ليا؟': [
    'Cette arme est-elle bonne pour moi ?',
    'Is this weapon good for me?',
    'Essa arma é boa para mim?',
    'Apakah senjata ini cocok untukku?',
    'Bagay ba sa akin ang armas na ito?',
    '这把武器适合我吗？',
    '이 무기가 나에게 맞나요?',
  ],
  'شنو كتعني هاد الصفات؟': [
    'Que signifient ces stats ?',
    'What do these stats mean?',
    'O que significam os atributos?',
    'Apa arti atribut ini?',
    'Ano ang ibig sabihin nito?',
    '这些属性是什么意思？',
    '이 능력치는 무슨 뜻인가요?',
  ],
  'التقييم تقريبي وكيتبدل مع تحديثات اللعبة. تأكد منو فاللعبة قبل ما تعتمد عليها.': [
    'Évaluation approximative, variable selon les mises à jour. Vérifie dans le jeu.',
    'Approximate ratings that change with updates. Check in game.',
    'Avaliação aproximada, muda com atualizações. Confira no jogo.',
    'Penilaian perkiraan, berubah tiap update. Cek di game.',
    'Tantiya lang at nagbabago sa update. Tingnan sa laro.',
    '评价为估计值，会随版本变化。请在游戏中确认。',
    '대략적인 평가이며 업데이트에 따라 달라집니다.',
  ],
  'كيقلب على الهيد شوت برصاصة وحدة': [
    'Cherche le headshot en une balle',
    'Goes for one-shot headshots',
    'Busca capa com um tiro',
    'Mencari headshot sekali tembak',
    'Headshot sa isang putok',
    '追求一枪爆头',
    '한 방 헤드샷 지향',
  ],
  'كيهجم ويقرب من العدو': [
    'Attaque et se rapproche',
    'Attacks and closes in',
    'Ataca e chega perto',
    'Menyerang dan mendekat',
    'Sumusugod at lumalapit',
    '主动进攻贴近敌人',
    '적에게 돌격',
  ],
  'كيقنص من بعيد': [
    'Tire de loin',
    'Snipes from afar',
    'Atira de longe',
    'Menembak dari jauh',
    'Bumabaril mula sa malayo',
    '远距离狙击',
    '멀리서 저격',
  ],
  'كيغطي على الفريق ويعاونو': [
    'Couvre et aide l\'équipe',
    'Covers and helps the team',
    'Cobre e ajuda o time',
    'Melindungi dan membantu tim',
    'Umaalalay sa team',
    '掩护并帮助队友',
    '팀을 엄호하고 지원',
  ],
  'مفتاح Gemini API': [
    'Clé API Gemini',
    'Gemini API key',
    'Chave da API Gemini',
    'API key Gemini',
    'Gemini API key',
    'Gemini API 密钥',
    'Gemini API 키',
  ],
  'صاوبو من aistudio.google.com ولصقو هنا. كيتحفظ غير فهاد الهاتف.': [
    'Crée-la sur aistudio.google.com et colle-la ici. Elle reste sur ce téléphone.',
    'Create it at aistudio.google.com and paste it here. It stays on this phone.',
    'Crie em aistudio.google.com e cole aqui. Fica só neste celular.',
    'Buat di aistudio.google.com lalu tempel di sini. Disimpan di HP ini saja.',
    'Gumawa sa aistudio.google.com at i-paste dito. Sa phone lang ito.',
    '在 aistudio.google.com 创建并粘贴到此处，仅保存在本机。',
    'aistudio.google.com에서 만들어 붙여넣으세요. 이 폰에만 저장됩니다.',
  ],
  'إلغاء': [
    'Annuler',
    'Cancel',
    'Cancelar',
    'Batal',
    'Kanselahin',
    '取消',
    '취소',
  ],
  'حفظ': [
    'Enregistrer',
    'Save',
    'Salvar',
    'Simpan',
    'I-save',
    '保存',
    '저장',
  ],
  'وصلتي للحد ديال الطلبات. تسنى شوية وعاود.': [
    'Limite de requêtes atteinte. Réessaie bientôt.',
    'Request limit reached. Try again soon.',
    'Limite atingido. Tente de novo em breve.',
    'Batas permintaan tercapai. Coba lagi nanti.',
    'Naabot ang limit. Subukan ulit mamaya.',
    '请求次数已达上限，请稍后再试。',
    '요청 한도에 도달했습니다. 잠시 후 다시 시도하세요.',
  ],
  'المفتاح ولا الطلب ما تقبلش (كود {0}). تأكد من المفتاح من الزر اللي لفوق.': [
    'Clé ou requête refusée (code {0}). Vérifie la clé avec le bouton en haut.',
    'Key or request rejected (code {0}). Check the key with the button above.',
    'Chave ou pedido recusado (código {0}). Confira a chave no botão acima.',
    'Key atau permintaan ditolak (kode {0}). Cek key lewat tombol di atas.',
    'Tinanggihan (code {0}). Tingnan ang key sa button sa taas.',
    '密钥或请求被拒绝(代码 {0})。请用上方按钮检查密钥。',
    '키 또는 요청이 거부되었습니다(코드 {0}). 위 버튼으로 키를 확인하세요.',
  ],
  'وقع مشكل (كود {0}). عاود من بعد.': [
    'Un problème est survenu (code {0}). Réessaie plus tard.',
    'Something went wrong (code {0}). Try later.',
    'Ocorreu um erro (código {0}). Tente mais tarde.',
    'Terjadi masalah (kode {0}). Coba lagi.',
    'May problema (code {0}). Subukan mamaya.',
    '出错了(代码 {0})，请稍后再试。',
    '문제가 발생했습니다(코드 {0}). 나중에 시도하세요.',
  ],
  'ما قدرتش نتصل. تأكد من الأنترنت وعاود.': [
    'Connexion impossible. Vérifie internet.',
    'Couldn\'t connect. Check your internet.',
    'Sem conexão. Verifique a internet.',
    'Gagal terhubung. Cek internet.',
    'Hindi makakonekta. Tingnan ang internet.',
    '无法连接，请检查网络。',
    '연결할 수 없습니다. 인터넷을 확인하세요.',
  ],
  'ما مزيانش ليك': [
    'Pas pour toi',
    'Not for you',
    'Não combina com você',
    'Tidak cocok',
    'Hindi bagay sa iyo',
    '不适合你',
    '맞지 않음',
  ],
  'يمشي الحال': [
    'Correct',
    'It\'s okay',
    'Dá para usar',
    'Lumayan',
    'Pwede na',
    '还可以',
    '그럭저럭',
  ],
  'مزيان ليك': [
    'Bon pour toi',
    'Good for you',
    'Boa para você',
    'Cocok buat kamu',
    'Bagay sa iyo',
    '适合你',
    '잘 맞음',
  ],
  'تقييم تقريبي حسب نوع السلاح وأسلوبك.': [
    'Évaluation approximative selon le type d\'arme et ton style.',
    'Rough rating based on weapon type and your style.',
    'Avaliação aproximada pelo tipo e seu estilo.',
    'Perkiraan berdasarkan jenis senjata dan gayamu.',
    'Tantiya ayon sa uri ng armas at istilo mo.',
    '根据武器类型和你的风格粗略评价。',
    '무기 종류와 스타일에 따른 대략적 평가.',
  ],
  'واش مزيان ليا؟': [
    'Bonne pour moi ?',
    'Good for me?',
    'É boa pra mim?',
    'Cocok untukku?',
    'Bagay ba sa akin?',
    '适合我吗？',
    '나에게 맞을까?',
  ],
  'مفتاح AI': [
    'Clé IA',
    'AI key',
    'Chave IA',
    'Key AI',
    'AI key',
    'AI 密钥',
    'AI 키',
  ],
  '1) شنو نوع اللعب ديالك؟': [
    '1) Quel est ton style ?',
    '1) What is your play style?',
    '1) Qual seu estilo?',
    '1) Apa gaya mainmu?',
    '1) Ano ang istilo mo?',
    '1) 你的打法是什么？',
    '1) 플레이 스타일은?',
  ],
  '2) اختار السلاح من اللائحة (بلا أنترنت):': [
    '2) Choisis l\'arme (sans internet) :',
    '2) Pick the weapon (offline):',
    '2) Escolha a arma (offline):',
    '2) Pilih senjata (offline):',
    '2) Piliin ang armas (offline):',
    '2) 从列表选武器(离线)：',
    '2) 목록에서 무기 선택(오프라인):',
  ],
  'ولا صيفط سكرين شوت ديال السلاح للـ AI:': [
    'Ou envoie une capture de l\'arme à l\'IA :',
    'Or send a weapon screenshot to the AI:',
    'Ou envie um print da arma para a IA:',
    'Atau kirim screenshot senjata ke AI:',
    'O magpadala ng screenshot sa AI:',
    '或把武器截图发给 AI：',
    '또는 무기 스크린샷을 AI에 보내기:',
  ],
  'اختار السكرين شوت': [
    'Choisir la capture',
    'Choose screenshot',
    'Escolher print',
    'Pilih screenshot',
    'Pumili ng screenshot',
    '选择截图',
    '스크린샷 선택',
  ],
  'حلل بالـ AI': [
    'Analyser avec l\'IA',
    'Analyze with AI',
    'Analisar com IA',
    'Analisis dengan AI',
    'Suriin gamit AI',
    'AI 分析',
    'AI로 분석',
  ],
  'الـ AI يقدر يغلط. جرب السلاح فـ Training.': [
    'L\'IA peut se tromper. Teste l\'arme à l\'entraînement.',
    'AI can be wrong. Test the weapon in Training.',
    'A IA pode errar. Teste no treino.',
    'AI bisa salah. Coba di Training.',
    'Puwedeng magkamali ang AI. Subukan sa Training.',
    'AI 可能出错，请在训练场试用。',
    'AI는 틀릴 수 있습니다. 훈련장에서 시험하세요.',
  ],
  'ابحث على الهاتف ديالك...': [
    'Cherche ton téléphone...',
    'Search your phone...',
    'Busque seu celular...',
    'Cari HP kamu...',
    'Hanapin ang phone mo...',
    '搜索你的手机...',
    '휴대폰 검색...',
  ],
  'ولا اختار الماركة ثم الهاتف:': [
    'Ou choisis la marque puis le téléphone :',
    'Or choose brand, then phone:',
    'Ou escolha a marca e o celular:',
    'Atau pilih merek lalu HP:',
    'O pumili ng brand at phone:',
    '或先选品牌再选手机：',
    '또는 브랜드와 기종 선택:',
  ],
  'ما لقيت حتى هاتف بهاد السمية.': [
    'Aucun téléphone trouvé.',
    'No phone found with that name.',
    'Nenhum celular encontrado.',
    'HP tidak ditemukan.',
    'Walang nakitang phone.',
    '未找到该手机。',
    '해당 휴대폰이 없습니다.',
  ],
  'شوف القيم وجرب حساسيتك': [
    'Voir les valeurs et tester',
    'See values and test yours',
    'Ver valores e testar',
    'Lihat nilai dan tes',
    'Tingnan at subukan',
    '查看数值并测试',
    '값 확인 및 테스트',
  ],
  'القيم مرجعية حسب نوع الهاتف، ماشي مجربة على كل موديل. جربها فـ Training Ground وبدلها حتى تلقى اللي كيناسبك.': [
    'Valeurs indicatives par type de téléphone, non testées sur chaque modèle. Ajuste-les à l\'entraînement.',
    'Reference values by phone type, not tested on every model. Adjust them in Training Ground.',
    'Valores por tipo de celular, não testados em todos. Ajuste no treino.',
    'Nilai acuan per jenis HP, belum diuji di semua model. Sesuaikan di Training.',
    'Reference ayon sa uri ng phone, hindi nasubok sa lahat. Ayusin sa Training.',
    '按手机类型给出的参考值，并非每款实测。请在训练场调整。',
    '기종 유형별 참고값이며 모든 모델에서 시험하지 않았습니다.',
  ],
  'القيم المرجعية:': [
    'Valeurs de référence :',
    'Reference values:',
    'Valores de referência:',
    'Nilai acuan:',
    'Reference values:',
    '参考值：',
    '기준값:',
  ],
  'جرب الحساسية ديالك': [
    'Teste ta sensibilité',
    'Test your sensitivity',
    'Teste sua sensi',
    'Tes sensi kamu',
    'Subukan ang sensi mo',
    '测试你的灵敏度',
    '내 감도 테스트',
  ],
  'هادي قيم بداية. جربها وبدلها حسب إحساسك.': [
    'Valeurs de départ. Ajuste selon ton ressenti.',
    'Starting values. Adjust to your feel.',
    'Valores iniciais. Ajuste ao seu gosto.',
    'Nilai awal. Sesuaikan dengan rasa.',
    'Panimulang values. Ayusin ayon sa gusto.',
    '初始值，按手感调整。',
    '시작값입니다. 감각에 맞게 조정하세요.',
  ],
  'حرك السلايدرات على حسب الحساسية اللي كتلعب بها دابا:': [
    'Règle les curseurs sur ta sensibilité actuelle :',
    'Set the sliders to your current sensitivity:',
    'Ajuste as barras para sua sensi atual:',
    'Geser sesuai sensi kamu sekarang:',
    'Itakda ayon sa gamit mong sensi:',
    '把滑块调到你当前的灵敏度：',
    '현재 감도에 맞게 슬라이더를 조절하세요:',
  ],
  'رجع للقيم المرجعية': [
    'Revenir aux valeurs de référence',
    'Reset to reference',
    'Voltar à referência',
    'Kembalikan ke acuan',
    'Ibalik sa reference',
    '恢复参考值',
    '기준값으로 되돌리기',
  ],
  'حرك شي سلايدر باش نحللو ليك الحساسية.': [
    'Bouge un curseur pour lancer l\'analyse.',
    'Move a slider to get your analysis.',
    'Mova uma barra para analisar.',
    'Geser satu slider untuk analisis.',
    'Galawin ang slider para masuri.',
    '移动滑块即可分析。',
    '슬라이더를 움직이면 분석합니다.',
  ],
  'علاج': [
    'Soins',
    'Healing',
    'Cura',
    'Heal',
    'Heal',
    '治疗',
    '치료',
  ],
  'سرعة': [
    'Vitesse',
    'Speed',
    'Velocidade',
    'Kecepatan',
    'Bilis',
    '移速',
    '속도',
  ],
  'معلومات على العدو': [
    'Infos ennemis',
    'Enemy info',
    'Informação do inimigo',
    'Info musuh',
    'Info sa kalaban',
    '敌人情报',
    '적 정보',
  ],
  'تخبي': [
    'Camouflage',
    'Stealth',
    'Furtividade',
    'Sembunyi',
    'Pagtatago',
    '隐蔽',
    '은신',
  ],
  'حماية / درع': [
    'Protection / bouclier',
    'Defense / shield',
    'Defesa / escudo',
    'Pertahanan / perisai',
    'Depensa / shield',
    '防护/护盾',
    '방어/보호막',
  ],
  'ضرر زايد': [
    'Dégâts bonus',
    'Extra damage',
    'Dano extra',
    'Damage tambahan',
    'Dagdag damage',
    '额外伤害',
    '추가 피해',
  ],
  'دقة': [
    'Précision',
    'Accuracy',
    'Precisão',
    'Akurasi',
    'Accuracy',
    '精准',
    '정확도',
  ],
  'قنابل': [
    'Grenades',
    'Grenades',
    'Granadas',
    'Granat',
    'Granada',
    '手雷',
    '수류탄',
  ],
  'إنعاش الصحاب': [
    'Réanimation',
    'Reviving',
    'Reviver aliados',
    'Revive teman',
    'Pag-revive',
    '救援队友',
    '팀원 소생',
  ],
  '{0} ({1} شخصيات بنفس القدرة)': [
    '{0} ({1} personnages avec la même compétence)',
    '{0} ({1} characters with the same effect)',
    '{0} ({1} personagens com o mesmo efeito)',
    '{0} ({1} karakter dengan efek sama)',
    '{0} ({1} karakter na pareho ang epekto)',
    '{0}（{1}个角色效果重复）',
    '{0} (같은 효과 캐릭터 {1}명)',
  ],
  '{0}: كيعطيك {1}': [
    '{0} : apporte {1}',
    '{0}: gives you {1}',
    '{0}: oferece {1}',
    '{0}: memberi {1}',
    '{0}: nagbibigay ng {1}',
    '{0}：提供{1}',
    '{0}: {1} 제공',
  ],
  'تركيبة ممتازة لـ {0}': [
    'Excellent combo pour {0}',
    'Excellent combo for {0}',
    'Combo excelente para {0}',
    'Kombo sangat bagus untuk {0}',
    'Napakagandang combo para sa {0}',
    '非常适合 {0} 的组合',
    '{0}에 훌륭한 조합',
  ],
  'تركيبة مزيانة ولكن ناقصها شي حاجة': [
    'Bon combo mais il manque quelque chose',
    'Good combo but something is missing',
    'Bom combo, mas falta algo',
    'Kombo bagus tapi ada yang kurang',
    'Maayos pero may kulang',
    '组合不错但有欠缺',
    '좋지만 부족한 점이 있음',
  ],
  'تركيبة ضعيفة لـ {0}': [
    'Combo faible pour {0}',
    'Weak combo for {0}',
    'Combo fraco para {0}',
    'Kombo lemah untuk {0}',
    'Mahinang combo para sa {0}',
    '不适合 {0} 的组合',
    '{0}에 약한 조합',
  ],
  '1) شنو الـ Role ديالك؟': [
    '1) Quel est ton rôle ?',
    '1) What is your role?',
    '1) Qual sua função?',
    '1) Apa role kamu?',
    '1) Ano ang role mo?',
    '1) 你的定位是什么？',
    '1) 역할은 무엇인가요?',
  ],
  '2) اختار 1 Active (⚡) و 3 Passive ({0}/4)': [
    '2) Choisis 1 Active (⚡) et 3 Passives ({0}/4)',
    '2) Pick 1 Active (⚡) and 3 Passive ({0}/4)',
    '2) Escolha 1 ativa (⚡) e 3 passivas ({0}/4)',
    '2) Pilih 1 Active (⚡) dan 3 Passive ({0}/4)',
    '2) Pumili ng 1 Active (⚡) at 3 Passive ({0}/4)',
    '2) 选1个主动(⚡)和3个被动({0}/4)',
    '2) 액티브 1개(⚡)와 패시브 3개 선택({0}/4)',
  ],
  'مسح': [
    'Effacer',
    'Clear',
    'Limpar',
    'Hapus',
    'Burahin',
    '清除',
    '지우기',
  ],
  'اختار على الأقل شخصيتين باش نحللو ليك التركيبة.': [
    'Choisis au moins deux personnages.',
    'Pick at least two characters.',
    'Escolha pelo menos dois personagens.',
    'Pilih minimal dua karakter.',
    'Pumili ng hindi bababa sa dalawa.',
    '至少选择两个角色。',
    '캐릭터를 두 명 이상 선택하세요.',
  ],
  'نقاط القوة': [
    'Points forts',
    'Strengths',
    'Pontos fortes',
    'Kelebihan',
    'Kalakasan',
    '优势',
    '강점',
  ],
  'ناقصك': [
    'Il te manque',
    'Missing',
    'Faltando',
    'Kurang',
    'Kulang',
    '缺少',
    '부족한 점',
  ],
  'زيادة على اللزوم': [
    'En trop',
    'Too much',
    'Em excesso',
    'Berlebihan',
    'Sobra',
    '过多',
    '과다',
  ],
  'اقتراح': [
    'Suggestion',
    'Suggestion',
    'Sugestão',
    'Saran',
    'Mungkahi',
    '建议',
    '추천',
  ],
  'التحليل مبني على وسوم صاوبتها من وصف القدرات، ماشي بيانات رسمية ولا ميتا مضمونة.': [
    'Analyse basée sur des étiquettes tirées des compétences, pas des données officielles.',
    'Based on tags made from skill descriptions, not official data or a guaranteed meta.',
    'Baseada em etiquetas das habilidades, não em dados oficiais.',
    'Berdasarkan label dari deskripsi skill, bukan data resmi.',
    'Batay sa mga tag mula sa skill, hindi opisyal na datos.',
    '基于技能描述的标签分析，并非官方数据。',
    '스킬 설명 기반 태그 분석이며 공식 자료가 아닙니다.',
  ],
};
