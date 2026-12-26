import 'dart:convert';
import 'dart:math';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

// আপনার সাইটের ঠিকানা দিন (শেষে / থাকবে)
const baseUrl = 'https://rahs1957.edu.bd/';

const vault = FlutterSecureStorage(); // লগইন তথ্য এনক্রিপ্ট করে রাখে
bool autoTried = false;
bool en = false; // ভাষা: false = বাংলা, true = English
String tr(String bn, String english) => en ? english : bn;
Future<void> saveLang(bool v) async {
  en = v;
  (await SharedPreferences.getInstance()).setBool('en', v);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    await FirebaseMessaging.instance.requestPermission();
  } catch (_) {}
  en = (await SharedPreferences.getInstance()).getBool('en') ?? false;
  runApp(MaterialApp(
      title: 'SKMH',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: brand, scaffoldBackgroundColor: const Color(0xFFF5F7F9)),
      home: const Splash()));
}

const appName = 'Ramshil Adarsha High School';

Widget logo(Color c, {double size = 84}) => Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.school, size: size, color: c),
      Text(appName, style: TextStyle(color: c, fontSize: 28, fontWeight: FontWeight.bold)),
      Text('Learn • Grow • Shine', style: TextStyle(color: c)),
    ]);

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Login()));
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: brand,
        body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          logo(Colors.white),
          const SizedBox(height: 32),
          Text(tr('শিক্ষাই আলো,\nগড়বে আগামী', 'Education is light,\nit builds tomorrow'),
              textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 24)),
        ])),
      );
}

Widget langSwitch(ValueChanged<bool> onChanged) => SegmentedButton<bool>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(backgroundColor: Colors.white, visualDensity: VisualDensity.compact),
      segments: const [ButtonSegment(value: false, label: Text('বাংলা')), ButtonSegment(value: true, label: Text('EN'))],
      selected: {en},
      onSelectionChanged: (v) => onChanged(v.first),
    );

const brand = Color(0xFF00695C);

const palette = [Color(0xFF00695C), Color(0xFF3F51B5), Color(0xFFD85A30), Color(0xFF8E44AD), Color(0xFF1976D2), Color(0xFFB7791F)];
String roleName(int r) {
  const m = {1: ['সুপার অ্যাডমিন', 'Super Admin'], 2: ['অ্যাডমিন', 'Admin'], 3: ['শিক্ষক', 'Teacher'],
    4: ['হিসাবরক্ষক', 'Accountant'], 5: ['লাইব্রেরিয়ান', 'Librarian'], 6: ['অভিভাবক', 'Parent'],
    7: ['শিক্ষার্থী', 'Student'], 8: ['রিসেপশনিস্ট', 'Receptionist']};
  return m[r]?[en ? 1 : 0] ?? tr('কর্মচারী', 'Staff');
}

// ওয়েবের হেডার, সাইডবার ও ফুটার লুকিয়ে পেজকে অ্যাপের মতো করে
const appStyle = r'''
var s = document.createElement('style');
s.textContent = `
.header, .sidebar-left, .page-header, .content-footer { display: none !important; }
.inner-wrapper { padding-top: 0 !important; }
.content-body { margin-left: 0 !important; padding: 12px !important; }
html, body { margin-top: 0 !important; background: #f4f6f8 !important; }
.panel { border-radius: 14px !important; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,.07) !important; }
.btn { border-radius: 10px !important; }
.form-control { border-radius: 10px !important; min-height: 42px; }

.whatsapp-popup, .dt-buttons { display: none !important; }
.panel-heading, .panel-body, .panel-footer { background: #fff !important; border-color: #eef0f2 !important; }
.tabs-custom .nav-tabs li.active a, .nav-tabs li.active a { color: #00695C !important; border-color: #00695C !important; }
.nav-tabs li.active a:after { background: #00695C !important; }
table thead th { background: #E3F1EC !important; color: #00695C !important; }
.panel-heading { border-top: 3px solid #00695C !important; }
.btn-default, .btn-primary { background: #00695C !important; border-color: #00695C !important; color: #fff !important; min-height: 44px; }
.pagination .active a { background: #00695C !important; border-color: #00695C !important; }
table.cards, table.cards tbody, table.cards tr, table.cards td { display: block; width: 100% !important; }
table.cards { border: 0 !important; }
table.cards thead { display: none; }
table.cards tr { border: 1px solid #e3e7ea; border-radius: 12px; margin-bottom: 10px; padding: 6px; }
table.cards td { display: flex; justify-content: space-between; gap: 12px; border: 0 !important; text-align: right; }
table.cards td:before { content: attr(data-l); font-weight: 600; color: #6b7780; text-align: left; }

.panel-body, .panel-body .row, .table-responsive { background: #fff !important; }
.form-group { margin-bottom: 14px !important; }
.control-label { font-weight: 600; color: #44515c; }
.select2-container .select2-selection--single { height: 46px !important; border-radius: 12px !important; border: 1px solid #d5dde2 !important; }
.select2-selection__rendered { line-height: 44px !important; }
.select2-selection__arrow { height: 44px !important; }
form .panel-footer { position: sticky; bottom: 0; z-index: 5; box-shadow: 0 -2px 8px rgba(0,0,0,.08); }
table.cards td input[type=text], table.cards td input[type=number] { width: 55% !important; text-align: center; font-size: 17px; }
table.cards td input[type=checkbox] { width: 26px; height: 26px; }
table.cards td { align-items: center; }

.table-responsive { border: 0 !important; }
table.cards tr { box-shadow: 0 2px 8px rgba(0,0,0,.06); padding: 12px !important; }
table.cards td { padding: 6px 2px !important; }
table.cards td.card-title { font-size: 17px; font-weight: 700; color: #00695C; justify-content: flex-start; border-bottom: 1px solid #eef0f2 !important; }
table.cards td.card-title:before { display: none; }
table.cards td .form-group { width: 55% !important; margin: 0 !important; }
table.cards td .form-group input { width: 100% !important; }
table.cards td.total { display: block; text-align: center; background: #E3F2EF; border-radius: 10px; padding: 10px !important; font-weight: 700; color: #00695C; }
table.cards td.total:before { display: none; }
table.cards td.total.over { background: #FDE8E8; color: #c62828; }
table.cards td.chips { display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 8px; }
table.cards td.chips:before, table.cards td.full:before { display: none; }
.chips .radio-custom { margin: 0 !important; padding: 0 !important; position: relative; }
.chips .radio-custom input { position: absolute; opacity: 0; }
.chips .radio-custom label { display: block; width: 100%; padding: 10px 2px !important; margin: 0; text-align: center; border: 1px solid #d5dde2; border-radius: 20px; }
.chips .radio-custom label:before, .chips .radio-custom label:after { display: none !important; }
.chips input:checked + label { background: #00695C; border-color: #00695C; color: #fff; font-weight: 700; }
.chips input[value=A]:checked + label { background: #d32f2f; border-color: #d32f2f; }
.chips input[value=L]:checked + label, .chips input[value=HD]:checked + label { background: #ef8f00; border-color: #ef8f00; }
table.cards td.full input { width: 100% !important; }
.select2-container .select2-selection--single .select2-selection__rendered { padding-top: 0 !important; padding-bottom: 0 !important; }
.select2-results__option--highlighted { background: #00695C !important; color: #fff !important; }
.select2-results__option { padding: 12px 14px !important; }
.select2-dropdown:not(:has(li:nth-child(9))) .select2-search--dropdown { display: none; }
`;
document.head.appendChild(s);
// তালিকার টেবিলকে কার্ডে রূপান্তর
function cards() {
  document.querySelectorAll('.content-body table').forEach(function (t) {
    // জটিল হেডারের টেবিল (রুটিন, রিপোর্ট) আগের মতোই থাকবে
    if (t.querySelectorAll('thead tr').length !== 1 || t.querySelector('thead [colspan], thead [rowspan]')) return;
    var head = Array.from(t.tHead.rows[0].cells).map(function (x) { return x.textContent.trim(); });
    var marks = !!t.querySelector('tbody input[type=text][name*="assessment"]');
    var att = !!t.querySelector('tbody input[type=radio]');
    t.classList.add('cards');
    Array.from(t.tBodies[0] ? t.tBodies[0].rows : []).forEach(function (r) {
      if (r.dataset.done) return;
      r.dataset.done = '1';
      var c = Array.from(r.cells);
      if (c.length !== head.length) return;
      c.forEach(function (d, i) { d.setAttribute('data-l', head[i]); });
      if (marks || att) {
        c[0].style.display = 'none';
        c[1].className += ' card-title';
        (marks ? [2, 3] : [3]).forEach(function (i) { c[i].style.display = 'none'; });
      }
      if (att) { c[4].className += ' chips'; c[5].className += ' full'; }
      if (marks) {
        var inputs = Array.from(r.querySelectorAll('input[type=text]'));
        var max = head.slice(6).reduce(function (a, h) { var m = h.match(/\((\d+)\)\s*$/); return a + (m ? +m[1] : 0); }, 0);
        inputs.forEach(function (x) { x.setAttribute('inputmode', 'decimal'); });
        var box = document.createElement('td');
        box.className = 'total';
        r.appendChild(box);
        var sum = function () {
          var total = 0, over = false;
          inputs.forEach(function (x, i) {
            var v = parseFloat(x.value) || 0, m = (head[6 + i] || '').match(/\((\d+)\)\s*$/);
            total += v;
            if (m && v > +m[1]) over = true;
          });
          box.textContent = 'Total: ' + total + ' / ' + max + (over ? '  ⚠' : '');
          box.classList.toggle('over', over);
        };
        r.addEventListener('input', sum);
        sum();
      }
    });
  });
}
cards();
document.querySelectorAll('.panel-title').forEach(function (e) {
  if (e.textContent.trim() === 'Select Ground') e.textContent = 'Select Criteria';
});
document.querySelectorAll('.content-body a, .content-body button').forEach(function (e) {
  if (e.textContent.trim() === 'Export To Excel') e.style.display = 'none';
});
new MutationObserver(cards).observe(document.body, {childList: true, subtree: true});
''';

// ওয়েবের সাইডবার পড়ে একই গঠনের মেনু বানায়
const readMenu = r'''
JSON.stringify((function f(ul) {
  return Array.from(ul.children).map(function (li) {
    var a = li.querySelector(':scope > a'), u = li.querySelector(':scope > ul');
    if (!a) return null;
    var h = a.getAttribute('href');
    return {t: a.textContent.replace(/\s+/g, ' ').trim(),
            h: (h && h.indexOf('#') !== 0 && h.indexOf('javascript') !== 0) ? a.href : '',
            c: u ? f(u) : []};
  }).filter(function (x) { return x && x.t && (x.h || x.c.length); });
})(document.querySelector('#sidebar-left ul.nav-main') || document.createElement('ul')))
''';

const sectionIcons = {
  'dashboard': Icons.dashboard, 'student': Icons.groups, 'parents': Icons.family_restroom, 'employee': Icons.badge,
  'attendance': Icons.fact_check, 'exam': Icons.assignment, 'onlineexam': Icons.quiz, 'fees': Icons.payments,
  'accounting': Icons.account_balance, 'payroll': Icons.wallet, 'library': Icons.local_library,
  'hostels': Icons.hotel, 'transport': Icons.directions_bus, 'inventory': Icons.inventory_2,
  'reception': Icons.support_agent, 'card_manage': Icons.badge_outlined, 'certificate': Icons.workspace_premium,
  'sendsmsmail': Icons.sms, 'school_settings': Icons.settings, 'settings': Icons.settings,
  'timetable': Icons.schedule, 'homework': Icons.menu_book, 'leave': Icons.beach_access,
  'event': Icons.event, 'communication': Icons.mail, 'attachments': Icons.folder, 'userrole': Icons.school,
};

IconData iconFor(Map m) {
  Map n = m;
  while ((n['h'] as String).isEmpty && (n['c'] as List).isNotEmpty) {
    n = n['c'][0];
  }
  final parts = Uri.parse(n['h']).pathSegments.where((p) => p.isNotEmpty && p != 'index.php').toList();
  for (final p in parts) {
    if (sectionIcons.containsKey(p)) return sectionIcons[p]!;
  }
  return Icons.widgets;
}

// হাজিরা/নম্বরের টেবিল পড়ে নেটিভ স্ক্রিনের জন্য তথ্য বানায়
const readForm = r'''
JSON.stringify((function () {
  var rows = []; window.__f = [];
  document.querySelectorAll('.content-body form table tbody tr').forEach(function (r) {
    var head = Array.from(r.closest('table').tHead ? r.closest('table').tHead.rows[0].cells : []).map(function (c) { return c.textContent.trim(); });
    var fields = [], radios = {};
    r.querySelectorAll('input:not([type=hidden]), select, textarea').forEach(function (x) {
      if (x.disabled) return;
      var cell = x.closest('td'), label = cell ? head[cell.cellIndex] || '' : '';
      var i = window.__f.push(x) - 1;
      if (x.type === 'radio') {
        var g = radios[x.name];
        if (!g) { g = radios[x.name] = {type: 'radio', label: '', value: -1, options: []}; fields.push(g); }
        var l = x.parentNode.querySelector('label');
        g.options.push({i: i, t: l ? l.textContent.trim() : x.value});
        if (x.checked) g.value = i;
      } else if (x.type === 'checkbox') {
        fields.push({type: 'check', i: i, label: label, value: x.checked});
      } else if (x.tagName !== 'SELECT') {
        fields.push({type: 'text', i: i, label: label, value: x.value, number: /assessment|mark/i.test(x.name)});
      }
    });
    if (fields.some(function (f) { return f.type === 'radio' || f.number; })) {
      var roll = head.findIndex(function (h) { return /roll|রোল/i.test(h); });
      rows.push({name: r.cells[1] ? r.cells[1].textContent.trim() : '', roll: roll < 0 ? '' : r.cells[roll].textContent.trim(), fields: fields});
    }
  });
  return rows;
})())
''';

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final user = TextEditingController(), pass = TextEditingController();
  bool busy = false, hidden = true, remember = true;

  @override
  void initState() {
    super.initState();
    restore();
  }

  Future<void> restore() async {
    try {
      user.text = await vault.read(key: 'user') ?? '';
      pass.text = await vault.read(key: 'pass') ?? '';
    } catch (_) {
      await vault.deleteAll();
    }
    if (mounted && !autoTried && user.text.isNotEmpty && pass.text.isNotEmpty) submit();
    autoTried = true;
  }

  Future<void> submit() async {
    setState(() => busy = true);
    String? error;
    try {
      final r = await http.post(Uri.parse('${baseUrl}api/login'),
          body: {'email': user.text, 'password': pass.text}).timeout(const Duration(seconds: 20));
      final d = jsonDecode(r.body);
      if (r.statusCode == 401) await vault.delete(key: 'pass');
      if (r.statusCode == 200) {
        if (remember) {
          await vault.write(key: 'user', value: user.text);
          await vault.write(key: 'pass', value: pass.text);
        } else {
          await vault.deleteAll();
        }
        if (!mounted) return;
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => Shell(d['role'], d['name'], d['token'], d['menu'])));
        return;
      }
      error = !en ? d['message'] : r.statusCode == 401 ? 'Wrong username or password'
          : r.statusCode == 429 ? 'Too many attempts. Try again in 15 minutes' : 'Login failed';
    } catch (_) {
      error = tr('সার্ভারে সংযোগ করা যাচ্ছে না', 'Cannot connect to the server');
    }
    if (!mounted) return;
    setState(() => busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? tr('সমস্যা হয়েছে', 'Something went wrong'))));
  }

  InputDecoration field(String label, IconData icon, [Widget? end]) => InputDecoration(
        labelText: label, prefixIcon: Icon(icon), suffixIcon: end, filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(child: ListView(padding: const EdgeInsets.all(24), children: [
          Align(alignment: Alignment.topRight,
              child: langSwitch((v) async { await saveLang(v); if (mounted) setState(() {}); })),
          const SizedBox(height: 16),
          Center(child: logo(brand)),
          const SizedBox(height: 28),
          Text(tr('লগইন করুন', 'Log in'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          Text(tr('আপনার অ্যাকাউন্টে প্রবেশ করুন', 'Access your account'), textAlign: TextAlign.center),
          const SizedBox(height: 24),
          TextField(controller: user, decoration: field(tr('ইউজারনেম', 'Username'), Icons.person)),
          const SizedBox(height: 14),
          TextField(controller: pass, obscureText: hidden, decoration: field(tr('পাসওয়ার্ড', 'Password'), Icons.lock,
              IconButton(onPressed: () => setState(() => hidden = !hidden), icon: Icon(hidden ? Icons.visibility_off : Icons.visibility)))),
          CheckboxListTile(
              contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading,
              value: remember, onChanged: (v) => setState(() => remember = v ?? true),
              title: Text(tr('আমাকে মনে রাখুন', 'Remember me'))),
          SizedBox(height: 54, child: FilledButton(
              style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              onPressed: busy ? null : submit,
              child: busy ? const CircularProgressIndicator() : Text(tr('লগইন করুন  →', 'Log in  →'), style: const TextStyle(fontSize: 18)))),
        ])),
      );
}

class Shell extends StatefulWidget {
  final int role;
  final String name, token;
  final List menu;
  const Shell(this.role, this.name, this.token, this.menu, {super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  late final WebViewController web;
  int base = 0;
  int tab = 0; // 0 হোম, 1 ড্যাশবোর্ড, 2 বার্তা, 3 প্রোফাইল
  String? page;
  String opened = '';
  String query = '';
  List tree = [];
  Map stats = {};
  List formRows = [];

  Future<void> detectForm() async {
    try {
      dynamic d = jsonDecode('${await web.runJavaScriptReturningResult(readForm)}');
      if (d is String) d = jsonDecode(d);
      if (mounted) setState(() => formRows = d is List ? d : []);
    } catch (_) {}
  }

  Future<void> openForm() async {
    await detectForm(); // সর্বশেষ মান নেওয়া
    if (!mounted || formRows.isEmpty) return;
    final changes = await Navigator.push<Map>(context, MaterialPageRoute(builder: (_) => EntryPage(page ?? '', formRows)));
    if (changes == null) return;
    // মানগুলো ওয়েবের ফর্মে বসিয়ে ওয়েবের Save বোতাম চাপা হয়
    await web.runJavaScript('''
(function (c) {
  var form = null;
  Object.keys(c).forEach(function (k) {
    var x = window.__f[+k]; if (!x) return;
    form = x.closest('form');
    if (x.type === 'radio') { if (c[k]) x.checked = true; }
    else if (x.type === 'checkbox') x.checked = c[k];
    else x.value = c[k];
    x.dispatchEvent(new Event('input', {bubbles: true}));
    x.dispatchEvent(new Event('change', {bubbles: true}));
  });
  var b = (form || window.__f[0].closest('form')).querySelector('[type=submit]');
  if (b) b.click(); else alert('Save button not found');
})(${jsonEncode(changes)});
''');
  }

  bool ready = false, loading = true, left = false, synced = false, failed = false;

  @override
  void initState() {
    super.initState();
    try {
      FirebaseMessaging.onMessage.listen((m) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${m.notification?.title}: ${m.notification?.body}')));
        }
      });
    } catch (_) {}
    web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) => setState(() { loading = true; failed = false; }),
        onWebResourceError: (e) {
          if (e.isForMainFrame ?? false) setState(() { failed = true; loading = false; });
        },
        onPageFinished: (url) {
          if (url.contains('/authentication')) {
            logout();
          } else if (!synced) {
            synced = true;
            setLanguage(en);
          } else {
            web.runJavaScript(appStyle).then((_) => detectForm()).then((_) => loadMenu()).then((_) => page == null || tree.isEmpty || stats.isEmpty ? loadStats() : null).whenComplete(() {
              if (mounted) setState(() { loading = false; ready = true; });
            });
          }
        },
      ))
      ..loadRequest(Uri.parse('${baseUrl}api/sso/${widget.token}'));
  }

  Future<void> setLanguage(bool v) async {
    await saveLang(v);
    if (!mounted) return;
    setState(() { loading = true; ready = false; tree = []; page = null; tab = 0; });
    web.loadRequest(Uri.parse('${baseUrl}translations/set_language/${v ? 'english' : 'bengali'}'));
  }

  // প্রিন্ট ও ডাউনলোডের জন্য একই পেজ ফোনের ব্রাউজারে খোলে
  Future<void> openInBrowser() async {
    try {
      final current = Uri.parse(await web.currentUrl() ?? baseUrl);
      var path = current.path.substring(Uri.parse(baseUrl).path.length);
      path = path.replaceFirst('index.php/', '');
      final pass = await vault.read(key: 'pass');
      final user = await vault.read(key: 'user');
      var target = current;
      if (user != null && pass != null) {
        final r = await http.post(Uri.parse('${baseUrl}api/login'), body: {'email': user, 'password': pass});
        if (r.statusCode == 200) {
          target = Uri.parse('${baseUrl}api/sso/${jsonDecode(r.body)['token']}').replace(queryParameters: {'next': path});
        }
      }
      await launchUrl(target, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('ব্রাউজার খোলা গেল না', 'Could not open the browser'))));
      }
    }
  }

  Future<Map> fetch(String path) async {
    final js = "var x=new XMLHttpRequest();x.open('GET',${jsonEncode(baseUrl + path)},false);x.send();x.status==200?x.responseText:'{}'";
    try {
      dynamic d = jsonDecode('${await web.runJavaScriptReturningResult(js)}');
      if (d is String) d = jsonDecode(d);
      return d is Map ? d : {};
    } catch (_) {
      return {};
    }
  }

  void push(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));

  bool subscribed = false;
  Future<void> subscribe() async {
    if (subscribed) return;
    try {
      final d = await fetch('appmsg/inbox');
      for (final t in d['topics'] ?? []) {
        await FirebaseMessaging.instance.subscribeToTopic('$t');
        subscribed = true;
      }
    } catch (_) {}
  }

  Future<void> loadStats() async {
    subscribe();
    final js = "var x=new XMLHttpRequest();x.open('GET','${baseUrl}appdata/summary',false);x.send();x.status==200?x.responseText:'{}'";
    try {
      dynamic d = jsonDecode('${await web.runJavaScriptReturningResult(js)}');
      if (d is String) d = jsonDecode(d);
      if (mounted && d is Map) setState(() => stats = d);
    } catch (_) {} // Appdata.php না থাকলে ড্যাশবোর্ড ছাড়াই চলবে
  }

  List<Widget> dashboard() {
    final info = {
      'students': [tr('মোট শিক্ষার্থী', 'Students'), Icons.groups],
      'present': [tr('আজ উপস্থিত', 'Present today'), Icons.how_to_reg],
      'collection': [tr('আজকের আদায়', "Today's collection"), Icons.payments],
      'due': [tr('এ বছরের বকেয়া', 'Due this year'), Icons.money_off],
      'attendance': [tr('উপস্থিতি', 'Attendance'), Icons.fact_check],
    };
    final List cards = stats['cards'] ?? [], week = stats['week'] ?? [], notices = stats['notices'] ?? [];
    var top = 1;
    for (final w in week) {
      if (w['n'] > top) top = w['n'];
    }
    return [
      if (cards.isNotEmpty)
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero, childAspectRatio: 1.6, mainAxisSpacing: 10, crossAxisSpacing: 10,
          children: [
            for (var i = 0; i < cards.length; i++)
              box(Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(info[cards[i]['k']]![1] as IconData, color: palette[i % palette.length]),
                Text(info[cards[i]['k']]![0] as String, style: const TextStyle(fontSize: 12)),
                FittedBox(child: Text('${cards[i]['v']}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
              ]), color: palette[i % palette.length].withAlpha(22)),
          ],
        ),
      if (week.isNotEmpty) ...[
        const SizedBox(height: 12),
        box(Column(children: [
          Text(tr('গত ৭ দিনের উপস্থিতি', 'Attendance, last 7 days'), style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final w in week)
              Expanded(child: Column(children: [
                Text('${w['n']}', style: const TextStyle(fontSize: 11)),
                Container(height: 4 + 80 * w['n'] / top, margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(4))),
                Text('${w['d']}', style: const TextStyle(fontSize: 10)),
              ])),
          ]),
        ])),
      ],
      if (notices.isNotEmpty) title(tr('সাম্প্রতিক নোটিশ', 'Recent notices')),
      for (final n in notices)
        Padding(padding: const EdgeInsets.only(top: 8), child: box(ListTile(
          leading: const Icon(Icons.campaign, color: Colors.deepOrange),
          title: Text('${n['title']}'), subtitle: Text('${n['start_date']}'),
        ))),
      const SizedBox(height: 8),
    ];
  }

  Future<void> loadMenu() async {
    dynamic d = jsonDecode('${await web.runJavaScriptReturningResult(readMenu)}');
    if (d is String) d = jsonDecode(d);
    if (mounted && d is List && d.isNotEmpty) setState(() => tree = d);
  }

  void open(String title, String path) {
    if (!ready) return;
    setState(() { page = title; loading = true; formRows = []; });
    opened = Uri.parse(baseUrl).resolve(path).toString();
    web.loadRequest(Uri.parse(opened));
  }

  void select(int n) {
    setState(() { tab = n; page = null; if (n < 2) base = n; query = ''; });
    if (n == 0 && ready) loadStats();
    if (n == 2) open(tr('বার্তা', 'Messages'), 'communication/mailbox/inbox');
    if (n == 3) open(tr('প্রোফাইল', 'Profile'), 'profile');
  }

  Future<void> logout() async {
    if (left) return;
    left = true;
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {}
    await WebViewCookieManager().clearCookies();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const Login()), (_) => false);
  }

  Widget bar(String text) => Container(
        color: brand,
        padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
        child: Row(children: [
          Expanded(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))),
          langSwitch(setLanguage),
          IconButton(onPressed: () async { await vault.deleteAll(); await logout(); }, icon: const Icon(Icons.logout, color: Colors.white)),
        ]),
      );

  Widget box(Widget child, {Color color = Colors.white, VoidCallback? onTap}) => Card(
        color: color, elevation: 0.5, margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: const EdgeInsets.all(12), child: child)),
      );

  // সাব-মেনুর লিংক দেখে আইকন বাছাই
  IconData subIcon(Map m) {
    if ((m['c'] as List).isNotEmpty) return Icons.folder;
    const keys = {
      'add': Icons.person_add, 'import': Icons.upload_file, 'category': Icons.category, 'disable': Icons.person_off,
      'view': Icons.list_alt, 'report': Icons.bar_chart, 'schedule': Icons.schedule, 'timetable': Icons.schedule,
      'mark': Icons.edit_note, 'grade': Icons.grade, 'term': Icons.date_range, 'hall': Icons.meeting_room,
      'distribution': Icons.pie_chart, 'setup': Icons.tune, 'template': Icons.description, 'generat': Icons.print,
      'attendance': Icons.fact_check, '_entry': Icons.fact_check, 'invoice': Icons.receipt_long, 'fees': Icons.payments,
      'salary': Icons.wallet, 'payment': Icons.payments, 'leave': Icons.beach_access, 'class': Icons.class_,
      'section': Icons.view_module, 'subject': Icons.menu_book, 'book': Icons.menu_book, 'sms': Icons.sms,
      'email': Icons.email, 'room': Icons.meeting_room, 'vehicle': Icons.directions_bus, 'route': Icons.alt_route,
      'question': Icons.quiz, 'exam': Icons.assignment, 'student': Icons.groups, 'employee': Icons.badge,
    };
    final path = Uri.parse('${m['h']}').path.toLowerCase();
    for (final e in keys.entries) {
      if (path.contains(e.key)) return e.value;
    }
    return Icons.article;
  }

  void showSection(Map m) => push(Scaffold(
        appBar: AppBar(backgroundColor: brand, foregroundColor: Colors.white, title: Text(m['t'])),
        body: GridView.count(
          crossAxisCount: 3, childAspectRatio: 0.9, mainAxisSpacing: 10, crossAxisSpacing: 10,
          padding: const EdgeInsets.all(14),
          children: [
            for (var i = 0; i < (m['c'] as List).length; i++) subBox(m['c'][i], palette[i % palette.length]),
          ],
        ),
      ));

  Widget subBox(Map m, Color color) => box(
        Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          CircleAvatar(backgroundColor: color.withAlpha(35), child: Icon(subIcon(m), color: color)),
          const SizedBox(height: 6),
          Text(m['t'], textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12)),
        ]),
        onTap: () {
          if ((m['c'] as List).isNotEmpty) {
            showSection(m);
          } else {
            Navigator.of(context).popUntil((r) => r.isFirst);
            open(m['t'], m['h']);
          }
        },
      );

  List<Map> leaves(List items, [String parent = '']) => [
        for (final m in items)
          if ((m['c'] as List).isEmpty)
            {'t': m['t'], 'h': m['h'], 'c': [], 'p': parent}
          else
            ...leaves(m['c'], m['t']),
      ];

  Widget title(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        child: Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      );

  // রোলের সবচেয়ে দরকারি ৪টি কাজ
  Widget quick() {
    const keys = ['student_entry', 'userrole/attendance', 'invoice', 'mark_entry', 'report_card', 'homework', 'class_schedule', 'student/view', 'student/add'];
    final all = leaves(tree);
    final picked = <Map>[];
    for (final k in keys) {
      final found = all.where((m) => '${m['h']}'.contains(k) && !picked.contains(m));
      if (found.isNotEmpty && picked.length < 4) picked.add(found.first);
    }
    if (picked.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      title(tr('দ্রুত কাজ', 'Quick actions')),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final m in picked)
            Expanded(child: InkWell(
              onTap: () => open(m['t'], m['h']),
              child: Column(children: [
                CircleAvatar(radius: 26, backgroundColor: brand, child: Icon(iconFor(m), color: Colors.white)),
                const SizedBox(height: 6),
                Text(m['t'], textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(fontSize: 12)),
              ]),
            )),
        ]),
      ),
    ]);
  }

  Widget home() {
    final dash = tree.isEmpty ? null : leaves(tree).where((m) => '${m['h']}'.contains('dashboard'));
    return Column(children: [
      bar(appName),
      Expanded(child: ListView(padding: const EdgeInsets.all(14), children: [
        box(Row(children: [
          CircleAvatar(radius: 32, backgroundColor: brand, child: Text(widget.name.characters.take(1).toString(),
              style: const TextStyle(color: Colors.white, fontSize: 26))),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(roleName(widget.role)),
          ])),
        ])),
        const SizedBox(height: 12),
        if (dash != null && dash.isNotEmpty)
          box(ListTile(
                leading: const Icon(Icons.insights, color: brand, size: 34),
                title: Text(tr('আজকের অবস্থা', "Today's overview")),
                trailing: const Icon(Icons.chevron_right),
              ),
              color: const Color(0xFFE3F2EF), onTap: () => open(dash.first['t'], dash.first['h'])),
        if (tree.isEmpty) const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
        else quick(),
        if (widget.role == 6 || widget.role == 7 || (stats['cards'] as List? ?? []).any((c) => c['k'] == 'students'))
          box(ListTile(
                leading: const Icon(Icons.contact_page, color: brand, size: 34),
                title: Text(widget.role == 6 || widget.role == 7 ? tr('প্রোফাইল ও ফি', 'Profile & fees') : tr('শিক্ষার্থী খুঁজুন', 'Find students')),
                trailing: const Icon(Icons.chevron_right),
              ),
              onTap: () => push(widget.role == 6 || widget.role == 7 ? StudentPage(fetch, 0) : StudentList(fetch))),
        const SizedBox(height: 10),
        box(ListTile(
              leading: const Icon(Icons.campaign, color: brand, size: 34),
              title: Text(tr('স্কুল বার্তা', 'School messages')),
              trailing: const Icon(Icons.chevron_right),
            ),
            onTap: () => push(MessagePage(fetch))),
        const SizedBox(height: 10),
        ...dashboard(),
      ])),
    ]);
  }

  Widget allMenu() {
    final items = query.isEmpty
        ? tree
        : leaves(tree).where((m) => '${m['p']} ${m['t']}'.toLowerCase().contains(query.toLowerCase())).toList();
    return Column(children: [
      bar(tr('সকল মেনু', 'All Menu')),
      Padding(padding: const EdgeInsets.all(12), child: TextField(
        onChanged: (v) => setState(() => query = v.trim()),
        decoration: InputDecoration(
          hintText: tr('মেনু খুঁজুন...', 'Search menu...'), prefixIcon: const Icon(Icons.search),
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      )),
      Expanded(child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, mainAxisExtent: 72, crossAxisSpacing: 10, mainAxisSpacing: 10),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final Map m = items[i];
          final color = palette[i % palette.length];
          return box(
            Row(children: [
              Icon(iconFor(m), color: color, size: 28),
              const SizedBox(width: 8),
              Expanded(child: Text(m['t'], maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
              Icon(Icons.chevron_right, color: color, size: 18),
            ]),
            onTap: () => (m['c'] as List).isEmpty ? open(m['t'], m['h']) : showSection(m),
          );
        },
      )),
    ]);
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop || page == null) return;
          if (await web.currentUrl() != opened && await web.canGoBack()) {
            web.goBack();
          } else {
            select(base);
          }
        },
        child: Scaffold(
          appBar: page == null
              ? AppBar(toolbarHeight: 0, backgroundColor: brand, scrolledUnderElevation: 0)
              : AppBar(backgroundColor: brand, foregroundColor: Colors.white, title: Text(page!), actions: [IconButton(onPressed: openInBrowser, tooltip: tr('প্রিন্ট / ডাউনলোড', 'Print / download'), icon: const Icon(Icons.print))], leading: BackButton(onPressed: () => select(base))),
          body: IndexedStack(index: page == null ? 0 : 1, children: [
            base == 0 ? home() : allMenu(),
            Stack(children: [
              WebViewWidget(controller: web),
              if (loading)
                const ColoredBox(color: Colors.white, child: Center(child: CircularProgressIndicator())),
              if (failed)
                ColoredBox(color: Colors.white, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.wifi_off, size: 64, color: brand),
                  const SizedBox(height: 12),
                  Text(tr('ইন্টারনেট সংযোগ দেখুন', 'Check your internet connection')),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: () => ready ? web.reload() : logout(), child: Text(tr('আবার চেষ্টা', 'Retry'))),
                ]))),
            ]),
          ]),
          floatingActionButton: page == null || formRows.isEmpty || loading ? null : FloatingActionButton.extended(
              backgroundColor: brand, foregroundColor: Colors.white,
              onPressed: openForm, icon: const Icon(Icons.phone_android),
              label: Text(tr('অ্যাপ ভিউতে পূরণ', 'Fill in app view'))),
          bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: select, destinations: [
            NavigationDestination(icon: const Icon(Icons.home), label: tr('হোম', 'Home')),
            NavigationDestination(icon: const Icon(Icons.grid_view), label: tr('সকল মেনু', 'All Menu')),
            NavigationDestination(icon: const Icon(Icons.mail), label: tr('বার্তা', 'Messages')),
            NavigationDestination(icon: const Icon(Icons.person), label: tr('প্রোফাইল', 'Profile')),
          ]),
        ),
      );
}

typedef Fetch = Future<Map> Function(String path);

class StudentList extends StatefulWidget {
  final Fetch fetch;
  final void Function(Map)? onPick;
  const StudentList(this.fetch, {this.onPick, super.key});
  @override
  State<StudentList> createState() => _StudentListState();
}

class _StudentListState extends State<StudentList> {
  List list = [], rows = [];
  bool busy = true;
  String query = '';
  String? classId, sectionId;

  @override
  void initState() {
    super.initState();
    search('');
    widget.fetch('appdata/filters').then((d) {
      if (mounted) setState(() => rows = d['rows'] ?? []);
    });
  }

  Widget filters() {
    final classes = <String, String>{}, sections = <String, String>{};
    for (final r in rows) {
      classes['${r['class_id']}'] = '${r['class']}';
      if ('${r['class_id']}' == classId && r['section_id'] != null) sections['${r['section_id']}'] = '${r['section']}';
    }
    Widget drop(String label, Map<String, String> items, String? value, ValueChanged<String?> changed) => Expanded(
          child: DropdownButtonFormField<String?>(
            key: ValueKey('$label$classId'),
            isExpanded: true,
            initialValue: value,
            decoration: InputDecoration(labelText: label),
            items: [
              DropdownMenuItem<String?>(value: null, child: Text(tr('সব', 'All'))),
              for (final e in items.entries) DropdownMenuItem<String?>(value: e.key, child: Text(e.value)),
            ],
            onChanged: changed,
          ),
        );
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [
      drop(tr('শ্রেণি', 'Class'), classes, classId, (v) {
        setState(() { classId = v; sectionId = null; });
        search(query);
      }),
      const SizedBox(width: 10),
      drop(tr('সেকশন', 'Section'), sections, sectionId, (v) {
        setState(() => sectionId = v);
        search(query);
      }),
    ]));
  }

  Future<void> search(String q) async {
    query = q;
    final d = await widget.fetch('appdata/students?q=${Uri.encodeQueryComponent(q)}&class_id=${classId ?? ''}&section_id=${sectionId ?? ''}');
    if (mounted) setState(() { list = d['list'] ?? []; busy = false; });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(backgroundColor: brand, foregroundColor: Colors.white, title: Text(tr('শিক্ষার্থী তালিকা', 'Students'))),
        body: Column(children: [
          Padding(padding: const EdgeInsets.all(12), child: TextField(
            textInputAction: TextInputAction.search,
            onSubmitted: search,
            decoration: InputDecoration(
              hintText: tr('নাম বা রোল লিখে সার্চ চাপুন', 'Type name or roll, then search'),
              prefixIcon: const Icon(Icons.search), filled: true, fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          )),
          filters(),
          if (busy) const LinearProgressIndicator(),
          if (!busy && list.isEmpty) Padding(padding: const EdgeInsets.all(32), child: Text(tr('কোনো তথ্য পাওয়া যায়নি', 'No students found'))),
          Expanded(child: ListView(children: [
            for (final m in list)
              Card(margin: const EdgeInsets.fromLTRB(12, 0, 12, 8), color: Colors.white, child: ListTile(
                leading: CircleAvatar(backgroundColor: brand, foregroundColor: Colors.white, child: Text('${m['roll']}', style: const TextStyle(fontSize: 12))),
                title: Text('${m['first_name']} ${m['last_name']}'),
                subtitle: Text('${m['class'] ?? ''} ${m['section'] ?? ''}'),
                trailing: '${m['guardian'] ?? ''}'.isEmpty ? null : IconButton(
                    icon: const Icon(Icons.call, color: brand),
                    onPressed: () => launchUrl(Uri(scheme: 'tel', path: '${m['guardian']}'))),
                onTap: () {
                  if (widget.onPick != null) {
                    widget.onPick!(m);
                    Navigator.pop(context);
                  } else {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => StudentPage(widget.fetch, int.parse('${m['id']}'))));
                  }
                },
              )),
          ])),
        ]),
      );
}

class StudentPage extends StatelessWidget {
  final Fetch fetch;
  final int id;
  const StudentPage(this.fetch, this.id, {super.key});

  Widget row(String label, dynamic value) => ListTile(dense: true, title: Text(label), trailing: Text('${value ?? '-'}'));

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(backgroundColor: brand, foregroundColor: Colors.white, title: Text(tr('প্রোফাইল', 'Profile')),
              bottom: TabBar(labelColor: Colors.white, unselectedLabelColor: Colors.white70,
                  tabs: [Tab(text: tr('তথ্য', 'Info')), Tab(text: tr('ফি', 'Fees'))])),
          body: FutureBuilder<Map>(
            future: fetch('appdata/student/$id'),
            builder: (_, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final Map? st = snap.data!['student'];
              if (st == null) return Center(child: Text(tr('তথ্য পাওয়া যায়নি', 'No information')));
              final Map info = snap.data!['info'] ?? {};
              final Map? fees = snap.data!['fees'];
              return TabBarView(children: [
                ListView(children: [
                  const SizedBox(height: 16),
                  const CircleAvatar(radius: 40, backgroundColor: brand, child: Icon(Icons.person, size: 48, color: Colors.white)),
                  Center(child: Text('${st['first_name']} ${st['last_name']}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                  row(tr('শ্রেণি', 'Class'), '${st['class'] ?? ''} ${st['section'] ?? ''}'),
                  row(tr('রোল', 'Roll'), st['roll']),
                  if (info.isNotEmpty) ...[
                    row(tr('রেজিস্টার নং', 'Register no'), info['register_no']),
                    row(tr('বাবার নাম', 'Father'), info['father_name']),
                    row(tr('মায়ের নাম', 'Mother'), info['mother_name']),
                    row(tr('অভিভাবকের ফোন', 'Guardian phone'), st['guardian']),
                    row(tr('জন্ম তারিখ', 'Birthday'), info['birthday']),
                    row(tr('রক্তের গ্রুপ', 'Blood group'), info['blood_group']),
                    row(tr('ঠিকানা', 'Address'), info['current_address']),
                  ],
                ]),
                fees == null
                    ? Center(child: Text(tr('ফি দেখার অনুমতি নেই', 'No permission to view fees')))
                    : ListView(padding: const EdgeInsets.all(12), children: [
                        Card(color: const Color(0xFFE3F2EF), child: row(tr('মোট বকেয়া', 'Total due'), '৳${fees['due']}')),
                        for (final f in fees['items'])
                          Card(color: Colors.white, child: ListTile(
                            title: Text('${f['name']}'),
                            subtitle: Text('৳${f['amount']}  •  ${f['date'] ?? ''}'),
                            trailing: Chip(
                              backgroundColor: f['status'] == 'paid' ? Colors.green.shade100 : f['status'] == 'partial' ? Colors.orange.shade100 : Colors.red.shade100,
                              label: Text(f['status'] == 'paid' ? tr('পরিশোধিত', 'Paid')
                                  : '${f['status'] == 'partial' ? tr('আংশিক', 'Partial') : tr('বকেয়া', 'Due')} ৳${f['due']}'),
                            ),
                          )),
                      ]),
              ]);
            },
          ),
        ),
      );
}

class MessagePage extends StatefulWidget {
  final Fetch fetch;
  const MessagePage(this.fetch, {super.key});
  @override
  State<MessagePage> createState() => _MessagePageState();
}

class _MessagePageState extends State<MessagePage> {
  List list = [];
  Map targets = {};
  String? topic, person;
  String audience = '';
  bool canReport = false;
  final body = TextEditingController();
  bool busy = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final d = await widget.fetch('appmsg/inbox');
    if (mounted) setState(() { list = d['list'] ?? []; targets = d['targets'] ?? {}; canReport = d['report'] == true; busy = false; });
  }

  void say(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  // কল রুমের লিংকসহ বার্তা পাঠিয়ে নিজে কলে ঢোকেন
  Future<void> startCall() async {
    final room = 'r${List.generate(16, (_) => Random.secure().nextInt(16).toRadixString(16)).join()}';
    body.text = '📞 লাইভ কল চলছে, যোগ দিতে চাপুন [call:$room]';
    if (await send()) await joinCall(room, true);
  }

  Future<void> joinCall(String room, bool host) async {
    final z = await widget.fetch('appmsg/zego');
    if (!mounted) return;
    if (z['id'] == null) {
      say(tr('কল সেটআপ করা হয়নি', 'Calling is not set up'));
      return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => SafeArea(child: ZegoUIKitPrebuiltCall(
          appID: z['id'], appSign: z['sign'], userID: z['uid'], userName: z['name'], callID: room,
          config: ZegoUIKitPrebuiltCallConfig.groupVoiceCall()..turnOnMicrophoneWhenJoining = host,
        ))));
  }

  Future<bool> send() async {
    var sent = false;
    setState(() => busy = true);
    try {
      final r = http.MultipartRequest('POST', Uri.parse('${baseUrl}appmsg/send'))
        ..fields.addAll({
          'email': await vault.read(key: 'user') ?? '',
          'password': await vault.read(key: 'pass') ?? '',
          'topic': topic!,
          'audience': audience,
          'body': body.text,
        });
      final res = await http.Response.fromStream(await r.send().timeout(const Duration(seconds: 60)));
      String message;
      try {
        message = '${jsonDecode(res.body)['message']}';
      } catch (_) {
        final text = res.body.replaceAll(RegExp(r'<[^>]*>|\s+'), ' ').trim();
        message = 'Error ${res.statusCode}: ${text.length > 150 ? text.substring(0, 150) : text}';
      }
      if (mounted) say(message);
      if (res.statusCode == 200) {
        body.clear();
        sent = true;
      }
    } catch (e) {
      if (mounted) say('${tr('পাঠানো যায়নি', 'Could not send')}: $e');
    }
    await load();
    return sent;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(backgroundColor: brand, foregroundColor: Colors.white, title: Text(tr('স্কুল বার্তা', 'School messages'))),
        body: ListView(padding: const EdgeInsets.all(12), children: [
          if (busy) const LinearProgressIndicator(),
          if (targets.isNotEmpty) ...[
            FilledButton.tonalIcon(
              icon: const Icon(Icons.payments),
              label: Text(tr('ফি রিমাইন্ডার', 'Fee reminder')),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReminderPage(widget.fetch))),
            ),
            DropdownButtonFormField<String>(
              isExpanded: true,
              decoration: InputDecoration(labelText: tr('কাদের পাঠাবেন', 'Send to')),
              items: [for (final e in targets.entries) DropdownMenuItem(value: '${e.key}', child: Text('${e.value}'))],
              onChanged: (v) => setState(() { topic = v; person = null; }),
            ),
            TextButton.icon(
              icon: const Icon(Icons.person_search),
              label: Text(person ?? tr('অথবা একজন শিক্ষার্থী বাছুন', 'Or pick one student')),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StudentList(widget.fetch,
                  onPick: (m) => setState(() { topic = 'st${m['id']}'; person = '${m['first_name']} ${m['last_name']} (${m['roll']})'; })))),
            ),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: '', label: Text(tr('দুজনই', 'Both'))),
                ButtonSegment(value: 's', label: Text(tr('শিক্ষার্থী', 'Student'))),
                ButtonSegment(value: 'p', label: Text(tr('অভিভাবক', 'Parent'))),
              ],
              selected: {audience},
              onSelectionChanged: (v) => setState(() => audience = v.first),
            ),
            TextField(controller: body, minLines: 3, maxLines: 6, maxLength: 1000,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: tr('বার্তা লিখুন', 'Write a message'), border: const OutlineInputBorder())),
            FilledButton.icon(
              icon: const Icon(Icons.send),
              label: Text(tr('পাঠান', 'Send')),
              onPressed: busy || topic == null || body.text.trim().isEmpty ? null : send,
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.call),
              label: Text(tr('লাইভ কল শুরু করুন', 'Start live call')),
              onPressed: busy || topic == null ? null : startCall,
            ),
            const Divider(height: 32),
          ],
          for (final m in list)
            Card(child: ListTile(
              leading: const Icon(Icons.mail, color: brand),
              title: Text('${m['body']}', maxLines: 2, overflow: TextOverflow.ellipsis),
              subtitle: Text('${m['date']}'),
              onTap: () {
                widget.fetch('appmsg/heard/${m['id']}');
                final call = RegExp(r'\[call:(r[0-9a-f]{16})\]').firstMatch('${m['body']}');
                if (call != null) {
                  joinCall(call.group(1)!, false);
                  return;
                }
                showDialog(context: context, builder: (_) => AlertDialog(content: SingleChildScrollView(child: Text('${m['body']}'))));
              },
              trailing: !canReport ? null : IconButton(
                  icon: const Icon(Icons.done_all),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HeardPage(widget.fetch, m['id'])))),
            )),
        ]),
      );
}

class HeardPage extends StatelessWidget {
  final Fetch fetch;
  final int id;
  const HeardPage(this.fetch, this.id, {super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(backgroundColor: brand, foregroundColor: Colors.white, title: Text(tr('কে পড়েছে', 'Who read'))),
        body: FutureBuilder<Map>(
          future: fetch('appmsg/report/$id'),
          builder: (_, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final List list = snap.data!['list'] ?? [];
            final String aud = snap.data!['audience'] ?? '';
            Widget mark(String label, dynamic at) => Chip(
                avatar: Icon(at == null ? Icons.close : Icons.check, size: 16, color: at == null ? Colors.red : Colors.green),
                label: Text(label));
            final s = list.where((m) => m['student'] != null).length;
            final p = list.where((m) => m['parent'] != null).length;
            return ListView(padding: const EdgeInsets.all(12), children: [
              if (aud != 'p') Text('${tr('শিক্ষার্থী পড়েছে', 'Students read')}: $s / ${list.length}'),
              if (aud != 's') Text('${tr('অভিভাবক পড়েছেন', 'Parents read')}: $p / ${list.length}'),
              for (final m in list)
                Card(child: ListTile(
                  title: Text('${m['roll']}. ${m['first_name']} ${m['last_name']}'),
                  subtitle: Wrap(spacing: 8, children: [
                    if (aud != 'p') mark(tr('শিক্ষার্থী', 'Student'), m['student']),
                    if (aud != 's') mark(tr('অভিভাবক', 'Parent'), m['parent']),
                  ]),
                )),
            ]);
          },
        ),
      );
}

class ReminderPage extends StatefulWidget {
  final Fetch fetch;
  const ReminderPage(this.fetch, {super.key});
  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  final classes = <String, String>{};
  List list = [];
  final picked = <int>{};
  String? classId;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    widget.fetch('appdata/filters').then((d) {
      if (mounted) setState(() { for (final r in d['rows'] ?? []) { classes['${r['class_id']}'] = '${r['class']} (${r['branch']})'; } });
    });
  }

  Future<void> load(String id) async {
    setState(() { classId = id; busy = true; list = []; picked.clear(); });
    final d = await widget.fetch('appmsg/due/$id');
    if (!mounted || id != classId) return;
    setState(() { list = d['list'] ?? []; picked.addAll([for (final m in list) m['id'] as int]); busy = false; });
  }

  Future<void> send() async {
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
          content: Text(tr('${picked.length} জন অভিভাবককে বার্তা পাঠাবেন?', 'Send to ${picked.length} parents?')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('না', 'No'))),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('হ্যাঁ', 'Yes'))),
          ],
        ));
    if (ok != true || !mounted) return;
    setState(() => busy = true);
    String message;
    try {
      final r = await http.post(Uri.parse('${baseUrl}appmsg/remind'), body: {
        'email': await vault.read(key: 'user') ?? '',
        'password': await vault.read(key: 'pass') ?? '',
        'class_id': classId!,
        'ids': picked.join(','),
      });
      message = '${jsonDecode(r.body)['message']}';
    } catch (e) {
      message = '${tr('পাঠানো যায়নি', 'Could not send')}: $e';
    }
    if (!mounted) return;
    setState(() { busy = false; picked.clear(); });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(backgroundColor: brand, foregroundColor: Colors.white, title: Text(tr('ফি রিমাইন্ডার', 'Fee reminder'))),
        body: Column(children: [
          Padding(padding: const EdgeInsets.all(12), child: DropdownButtonFormField<String>(
            isExpanded: true,
            decoration: InputDecoration(labelText: tr('শ্রেণি', 'Class')),
            items: [for (final e in classes.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
            onChanged: busy ? null : (v) => load(v!),
          )),
          if (busy) const LinearProgressIndicator(),
          if (!busy && classId != null && list.isEmpty) Text(tr('কোনো বকেয়া পাওয়া যায়নি', 'No dues found')),
          Expanded(child: ListView(children: [
            for (final m in list)
              CheckboxListTile(
                value: picked.contains(m['id']),
                onChanged: (v) => setState(() => v! ? picked.add(m['id']) : picked.remove(m['id'])),
                title: Text('${m['roll']}. ${m['name']}'),
                subtitle: Text('৳${m['due']}'),
              ),
          ])),
          SafeArea(child: Padding(padding: const EdgeInsets.all(12), child: SizedBox(width: double.infinity, child: FilledButton(
              onPressed: busy || picked.isEmpty ? null : send, child: Text('${tr('পাঠান', 'Send')} (${picked.length})'))))),
        ]),
      );
}

class EntryPage extends StatefulWidget {
  final String title;
  final List rows;
  const EntryPage(this.title, this.rows, {super.key});
  @override
  State<EntryPage> createState() => _EntryPageState();
}

class _EntryPageState extends State<EntryPage> {
  Map<String, dynamic> result() {
    final out = <String, dynamic>{};
    for (final r in widget.rows) {
      for (final f in r['fields']) {
        if (f['type'] == 'radio') {
          if (f['value'] != -1) out['${f['value']}'] = true;
        } else {
          out['${f['i']}'] = f['value'];
        }
      }
    }
    return out;
  }

  Widget field(Map f) {
    if (f['type'] == 'radio') {
      return Wrap(spacing: 8, children: [
        for (final o in f['options'])
          ChoiceChip(label: Text('${o['t']}'), selected: f['value'] == o['i'], onSelected: (_) => setState(() => f['value'] = o['i'])),
      ]);
    }
    if (f['type'] == 'check') {
      return SwitchListTile(contentPadding: EdgeInsets.zero, title: Text('${f['label']}'), value: f['value'], onChanged: (v) => setState(() => f['value'] = v));
    }
    return Padding(padding: const EdgeInsets.only(top: 8), child: TextFormField(
      initialValue: '${f['value']}',
      keyboardType: f['number'] == true ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      decoration: InputDecoration(labelText: '${f['label']}', border: const OutlineInputBorder(), isDense: true),
      onChanged: (v) => f['value'] = v,
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(backgroundColor: brand, foregroundColor: Colors.white, title: Text(widget.title)),
        // সব কার্ড একসাথে রাখা হয়, যাতে স্ক্রল করলে লেখা মান না হারায়
        body: SingleChildScrollView(padding: const EdgeInsets.all(12), child: Column(children: [
          for (final r in widget.rows)
            Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('${r['roll']}  ${r['name']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              for (final f in r['fields']) field(f),
            ]))),
        ])),
        bottomNavigationBar: SafeArea(child: Padding(padding: const EdgeInsets.all(12), child: FilledButton(
            onPressed: () => Navigator.pop(context, result()), child: Text(tr('সংরক্ষণ করুন', 'Save'))))),
      );
}
