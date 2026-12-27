import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'api_service.dart';
import 'ui_theme.dart';

void main() => runApp(const DdcApp());

class DdcApp extends StatelessWidget {
  const DdcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DDC Apps V.02',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const SplashCheckScreen(),
    );
  }
}

class SplashCheckScreen extends StatefulWidget {
  const SplashCheckScreen({super.key});
  @override
  State<SplashCheckScreen> createState() => _SplashCheckScreenState();
}

class _SplashCheckScreenState extends State<SplashCheckScreen> {
  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('staffId') ?? '';
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => id.isNotEmpty ? const DashboardScreen() : const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: AppBackground(child: Center(child: CircularProgressIndicator(color: Colors.white))));
}

Widget _astroLogoWithGlow() {
  return Stack(
    alignment: Alignment.center,
    children: [
      ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: ColorFiltered(
          colorFilter: const ColorFilter.mode(
            Color(0xFF4FC3F7),
            BlendMode.srcIn,
          ),
          child: Image.asset(
            'logo.png',
            height: 95,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ),
      ),
      Image.asset(
        'logo.png',
        height: 95,
        errorBuilder: (_, __, ___) => const Text(
          "ASTRO",
          style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: Colors.white),
        ),
      ),
    ],
  );
}

// 1. HALAMAN LOG IN & FORGOT PASSWORD SESUAI MOCKUP
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _isError = false;
  bool _loading = false;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _doLogin() async {
    setState(() { _loading = true; _isError = false; });
    final res = await ApiService.postRequest({
      "action": "login",
      "username": _userCtrl.text.trim(),
      "password": _passCtrl.text.trim(),
    });
    setState(() => _loading = false);

    if (res["status"] == "success") {
      final u = res["user"];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("staffId", u["staffId"] ?? "");
      await prefs.setString("name", u["name"] ?? "");
      await prefs.setString("department", u["department"] ?? "");
      await prefs.setString("username", u["username"] ?? "");
      await prefs.setString("photoUrl", u["photoUrl"] ?? "");
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
    } else {
      setState(() => _isError = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _astroLogoWithGlow(),
                const SizedBox(height: 18),
                const Text("DDC Apps V.02", style: TextStyle(color: Color(0xFF81D4FA), fontSize: 24, fontStyle: FontStyle.italic)),
                const SizedBox(height: 28),
                _styledField(_userCtrl, "Username", false, _isError),
                const SizedBox(height: 14),
                _styledField(
                  _passCtrl,
                  "Password",
                  _obscurePassword,
                  _isError,
                  suffixIcon: IconButton(
                    tooltip: _obscurePassword ? "Show password" : "Hide password",
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.white,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _glossyButton("Forgot Password", () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()));
                      }),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _glossyButton(_loading ? "..." : "Log In", _loading ? null : _doLogin),
                    ),
                  ],
                ),
                if (_isError) ...[
                  const SizedBox(height: 18),
                  const Text(
                    "Username or password is incorrect. Please reset it by clicking the 'Forgot Password' button!",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red, fontSize: 13.5, fontWeight: FontWeight.bold),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _idCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  bool _obscureNewPassword = true;
  bool _loading = false;
  bool _success = false;
  String? _errMsg;

  @override
  void dispose() {
    _idCtrl.dispose();
    _newPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _savePassword() async {
    if (_idCtrl.text.trim().isEmpty || _newPassCtrl.text.trim().isEmpty) {
      setState(() => _errMsg = "Staff ID dan New Password wajib diisi");
      return;
    }
    setState(() { _loading = true; _errMsg = null; _success = false; });
    final res = await ApiService.postRequest({
      "action": "resetPassword",
      "staffId": _idCtrl.text.trim(),
      "newPassword": _newPassCtrl.text.trim(),
    });
    setState(() => _loading = false);
    if (res["status"] == "success") {
      setState(() => _success = true);
    } else {
      setState(() => _errMsg = res["message"] ?? "Staff ID tidak ditemukan");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _astroLogoWithGlow(),
                const SizedBox(height: 18),
                const Text("DDC Apps V.02", style: TextStyle(color: Color(0xFF81D4FA), fontSize: 24, fontStyle: FontStyle.italic)),
                const SizedBox(height: 28),
                _styledField(_idCtrl, "Staff ID", false, false),
                const SizedBox(height: 14),
                _styledField(
                  _newPassCtrl,
                  "New Password",
                  _obscureNewPassword,
                  false,
                  suffixIcon: IconButton(
                    tooltip: _obscureNewPassword ? "Show password" : "Hide password",
                    icon: Icon(
                      _obscureNewPassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.white,
                    ),
                    onPressed: () => setState(() => _obscureNewPassword = !_obscureNewPassword),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(width: 150, child: _glossyButton(_loading ? "..." : "Save", _loading ? null : _savePassword)),
                if (_errMsg != null) ...[
                  const SizedBox(height: 14),
                  Text(_errMsg!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                ],
                if (_success) ...[
                  const SizedBox(height: 16),
                  const Text(
                    "Password reset successful. Please log back in to access the Dashboard by clicking the Log In link below.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF00E676), fontSize: 13.5, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Log In", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _styledField(
  TextEditingController ctrl,
  String hint,
  bool obscure,
  bool isError, {
  Widget? suffixIcon,
}) {
  return Container(
    decoration: BoxDecoration(
      color: isError ? Colors.red.withOpacity(0.28) : Colors.white.withOpacity(0.45),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: isError ? Colors.red : const Color(0xFF29B6F6), width: 2),
      boxShadow: [BoxShadow(color: (isError ? Colors.red : const Color(0xFF29B6F6)).withOpacity(0.4), blurRadius: 8)],
    ),
    child: TextField(
      controller: ctrl,
      obscureText: obscure,
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white, fontSize: 16),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white70, fontStyle: FontStyle.italic),
        border: InputBorder.none,
        contentPadding: EdgeInsets.only(
          top: 12,
          bottom: 12,
          left: suffixIcon != null ? 48 : 14,
          right: suffixIcon != null ? 4 : 14,
        ),
        suffixIcon: suffixIcon,
      ),
    ),
  );
}

Widget _glossyButton(String label, VoidCallback? onTap) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF29B6F6), Color(0xFF0288D1)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF81D4FA), width: 1.5),
        boxShadow: [BoxShadow(color: const Color(0xFF29B6F6).withOpacity(0.5), blurRadius: 8)],
      ),
      child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
    ),
  );
}

// 2. DASHBOARD SESUAI MOCKUP
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  String staffId = "", name = "", department = "", photoUrl = "";
  bool isLoading = true;
  Map<String, dynamic> staffSummary = {};
  List<dynamic> dailyTasks = [];
  List<dynamic> monthlyLines = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future _load() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    staffId = prefs.getString("staffId") ?? "";
    name = prefs.getString("name") ?? "";
    department = prefs.getString("department") ?? "";
    photoUrl = prefs.getString("photoUrl") ?? "";
    final res = await ApiService.postRequest({"action": "getDashboard", "staffId": staffId});
    if (mounted) {
      setState(() {
        isLoading = false;
        if (res["status"] == "success") {
          staffSummary = res["staffSummary"] ?? {};
          dailyTasks = res["dailyTasks"] ?? [];
          monthlyLines = res["monthlyLines"] ?? [];
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: CustomGlassSidebar(name: name, department: department, staffId: staffId, photoUrl: photoUrl, onRefreshParent: _load),
      body: AppBackground(
        child: Column(
          children: [
            WelcomeHeader(name: name, onMenuTap: () => _scaffoldKey.currentState?.openDrawer()),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                        children: [
                          // CARD 1: TOTAL SKU COUNTED BY STAFF
                          GlassCard(
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text("Total SKU Counted by Staff :", style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Colors.black)),
                                    Text("${staffSummary['total'] ?? 0} SKU", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.black)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                _styledGridTable(
                                  headers: const ["List Gang TA", "DCC IC", "DCC QA", "DCC Rokok", "DCC Khusus"],
                                  flexes: const [1, 1, 1, 1, 1],
                                  rows: [
                                    [
                                      "${staffSummary['gangTa'] ?? 0}",
                                      "${staffSummary['dccIc'] ?? 0}",
                                      "${staffSummary['dccQa'] ?? 0}",
                                      "${staffSummary['dccRokok'] ?? 0}",
                                      "${staffSummary['dccKhusus'] ?? 0}",
                                    ]
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          // CARD 2: DAILY MONITORING TASK
                          GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Daily Monitoring Task :", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black)),
                                const SizedBox(height: 6),
                                _styledGridTable(
                                  headers: const ["No.", "Task", "Total SKU", "Completed", "%"],
                                  flexes: const [1, 1, 1, 1, 1],
                                  leftAlignCol: 1,
                                  rows: dailyTasks.map((t) => [
                                    "${t['no']}",
                                    "${t['task']}",
                                    "${t['totalSku']}",
                                    "${t['completed']}",
                                    "${t['percent']}",
                                  ]).toList(),
                                ),
                                const SizedBox(height: 6),
                                const Text("Silahkan pilih salah satu Task di Sidebar untuk menyelesaikan List Task di atas.", style: TextStyle(fontSize: 10.5, fontStyle: FontStyle.italic)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          // CARD 3: MONTHLY MONITORING SKU BY LINE
                          GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Monthly Monitoring SKU By Line :", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black)),
                                const SizedBox(height: 6),
                                _styledGridTable(
                                  headers: const ["No.", "Line", "Total SKU", "Counted", "%"],
                                  flexes: const [1, 1, 1, 1, 1],
                                  rows: monthlyLines.map((l) => [
                                    "${l['no']}",
                                    "${l['line']}",
                                    "${l['totalSku']}",
                                    "${l['counted']}",
                                    "${l['percent']}",
                                  ]).toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _styledGridTable({required List<String> headers, required List<int> flexes, required List<List<String>> rows, int? leftAlignCol}) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: Colors.white, width: 1)),
      child: Column(
        children: [
          Container(
            height: 28,
            color: const Color(0xFF145E82),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(headers.length, (i) => Expanded(
                flex: flexes[i],
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(border: Border(right: i < headers.length - 1 ? const BorderSide(color: Colors.white, width: 1) : BorderSide.none)),
                  child: Text(
                    headers[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold),
                  ),
                ),
              )),
            ),
          ),
          ...List.generate(rows.length, (rIdx) {
            final row = rows[rIdx];
            final isTotalRow = row.length > 1 && row[1].toLowerCase() == "total";
            return Container(
              height: 26,
              decoration: BoxDecoration(
                color: isTotalRow ? const Color(0xFFECEFF1) : (rIdx % 2 == 0 ? const Color(0xFFCFD8DC) : const Color(0xFFE0E5E8)),
                border: const Border(top: BorderSide(color: Colors.white, width: 1)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: List.generate(row.length, (cIdx) => Expanded(
                  flex: flexes[cIdx],
                  child: Container(
                    alignment: (leftAlignCol == cIdx && !isTotalRow) ? Alignment.centerLeft : Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      border: Border(
                        right: cIdx < row.length - 1 ? const BorderSide(color: Colors.white, width: 1) : BorderSide.none,
                      ),
                    ),
                    child: Text(
                      row[cIdx],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 9.5, fontWeight: isTotalRow ? FontWeight.bold : FontWeight.normal, color: Colors.black87),
                    ),
                  ),
                )),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// 3. HALAMAN SETTING SESUAI MOCKUP
class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});
  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _nameCtrl = TextEditingController();
  final _photoFileCtrl = TextEditingController();
  String staffId = "", name = "", department = "", photoUrl = "";
  String? _newPhotoBase64;
  bool isSavingProfile = false, isLoadingLines = true, isSavingLines = false;
  final List<String> lineOptions = [
    "", "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O",
    "TRANSIT", "PALLET", "NH", "CF", "CC", "RP", "RF", "RB", "HD", "BADSTOCK"
  ];
  final List<String> underOptions = ["", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "ALL"];
  List<dynamic> lineRows = List.generate(5, (_) => {"line": "", "under": "", "totalSku": 0});

  @override
  void initState() {
    super.initState();
    _initSetting();
  }

  Future _initSetting() async {
    final prefs = await SharedPreferences.getInstance();
    staffId = prefs.getString("staffId") ?? "";
    name = prefs.getString("name") ?? "";
    department = prefs.getString("department") ?? "";
    photoUrl = prefs.getString("photoUrl") ?? "";
    _nameCtrl.text = name;
    final res = await ApiService.postRequest({"action": "getLineSetting", "department": department});
    if (mounted) {
      setState(() {
        isLoadingLines = false;
        if (res["status"] == "success" && res["rows"] != null) {
          final fetched = List.from(res["rows"]);
          for (int i = 0; i < 5 && i < fetched.length; i++) {
            lineRows[i] = fetched[i];
          }
        }
      });
    }
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      imageQuality: 70,
    );
    if (picked != null) {
      Uint8List bytes = await picked.readAsBytes();
      if (bytes.lengthInBytes > 512000) {
        final decoded = img.decodeImage(bytes);
        if (decoded != null) {
          final resized = decoded.width > 600 ? img.copyResize(decoded, width: 600) : decoded;
          bytes = Uint8List.fromList(img.encodeJpg(resized, quality: 70));
        }
      }
      if (bytes.lengthInBytes > 512000) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Maximal file Upload 500 kb!")),
        );
        return;
      }
      setState(() {
        _newPhotoBase64 = base64Encode(bytes);
        _photoFileCtrl.text = picked.name;
      });
    }
  }

  Future _saveAccount() async {
    setState(() => isSavingProfile = true);
    final res = await ApiService.postRequest({
      "action": "updateProfile",
      "staffId": staffId,
      "newName": _nameCtrl.text.trim(),
      "photoBase64": _newPhotoBase64 ?? "",
      "fileName": "${staffId}_${DateTime.now().millisecondsSinceEpoch}.jpg",
    });
    setState(() => isSavingProfile = false);
    if (res["status"] == "success") {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("name", res["name"] ?? _nameCtrl.text.trim());
      await prefs.setString("photoUrl", res["photoUrl"] ?? photoUrl);
      setState(() {
        name = res["name"] ?? _nameCtrl.text.trim();
        photoUrl = res["photoUrl"] ?? photoUrl;
        _newPhotoBase64 = null;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Akun berhasil di-update!")));
    }
  }

  Future _saveLines() async {
    setState(() => isSavingLines = true);
    final res = await ApiService.postRequest({"action": "saveLineSetting", "department": department, "rows": lineRows});
    setState(() => isSavingLines = false);
    if (res["status"] == "success") {
      setState(() {
        final fetched = List.from(res["rows"]);
        for (int i = 0; i < 5 && i < fetched.length; i++) {
          lineRows[i] = fetched[i];
        }
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Setting DCC by Line berhasil di-update!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final int sumSku = lineRows.fold(0, (s, e) => s + (int.tryParse("${e['totalSku']}") ?? 0));
    return Scaffold(
      key: _scaffoldKey,
      drawer: CustomGlassSidebar(name: name, department: department, staffId: staffId, photoUrl: photoUrl, onRefreshParent: _initSetting),
      body: AppBackground(
        child: Column(
          children: [
            WelcomeHeader(name: name, onMenuTap: () => _scaffoldKey.currentState?.openDrawer()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                children: [
                  // CARD EDIT ACCOUNT
                  GlassCard(
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                Container(
                                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFF145E82), width: 3)),
                                  child: CircleAvatar(
                                    radius: 42,
                                    backgroundColor: Colors.white,
                                    backgroundImage: _newPhotoBase64 != null
                                        ? MemoryImage(base64Decode(_newPhotoBase64!))
                                        : (photoUrl.isNotEmpty ? NetworkImage(photoUrl) as ImageProvider : null),
                                    child: (_newPhotoBase64 == null && photoUrl.isEmpty) ? const Icon(Icons.person, size: 50, color: Colors.grey) : null,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(name.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                Text(department, style: const TextStyle(fontSize: 10.5)),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Edit Account", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 6),
                                  const Text("Edit Name", style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Container(
                                          height: 32,
                                          color: Colors.white,
                                          child: TextField(
                                            controller: _nameCtrl,
                                            style: const TextStyle(fontSize: 12),
                                            decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 8)),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      SizedBox(
                                        height: 32,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 12)),
                                          onPressed: () => setState(() => name = _nameCtrl.text.trim()),
                                          child: const Text("Save", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  const Text("Upload Photo Profile", style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: _pickPhoto,
                                          child: Container(
                                            height: 32,
                                            color: Colors.white,
                                            child: TextField(
                                              controller: _photoFileCtrl,
                                              enabled: false,
                                              style: const TextStyle(fontSize: 11, color: Colors.black),
                                              decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 8)),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      SizedBox(
                                        height: 32,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 10)),
                                          onPressed: _pickPhoto,
                                          child: const Text("Upload", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  const Text("* Maximal file Upload 500 kb", style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, minimumSize: const Size(85, 34)),
                              onPressed: _initSetting,
                              child: const Text("Cancel", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1DB954), foregroundColor: Colors.white, minimumSize: const Size(85, 34)),
                              onPressed: isSavingProfile ? null : _saveAccount,
                              child: Text(isSavingProfile ? "..." : "Update", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // CARD SETTING DCC BY LINE
                  GlassCard(
                    child: isLoadingLines
                        ? const Center(child: CircularProgressIndicator())
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Setting DCC by Line", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _blueHeaderBox("Line", 3),
                                  const SizedBox(width: 8),
                                  _blueHeaderBox("Under", 3),
                                  const SizedBox(width: 8),
                                  _blueHeaderBox("Total SKU", 3),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ...List.generate(5, (idx) {
                                final cLine = lineRows[idx]["line"].toString();
                                final cUnder = lineRows[idx]["under"].toString();
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: Container(
                                          height: 34,
                                          padding: const EdgeInsets.symmetric(horizontal: 6),
                                          color: Colors.white,
                                          child: DropdownButtonHideUnderline(
                                            child: DropdownButton<String>(
                                              value: lineOptions.contains(cLine) ? cLine : "",
                                              isExpanded: true,
                                              icon: const Icon(Icons.arrow_drop_down, color: Colors.black),
                                              items: lineOptions.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 12)))).toList(),
                                              onChanged: (v) => setState(() => lineRows[idx]["line"] = v ?? ""),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        flex: 3,
                                        child: Container(
                                          height: 34,
                                          padding: const EdgeInsets.symmetric(horizontal: 6),
                                          color: Colors.white,
                                          child: DropdownButtonHideUnderline(
                                            child: DropdownButton<String>(
                                              value: underOptions.contains(cUnder) ? cUnder : "",
                                              isExpanded: true,
                                              icon: const Icon(Icons.arrow_drop_down, color: Colors.black),
                                              items: underOptions.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 12)))).toList(),
                                              onChanged: (v) => setState(() => lineRows[idx]["under"] = v ?? ""),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        flex: 3,
                                        child: Container(
                                          height: 34,
                                          alignment: Alignment.center,
                                          color: Colors.white,
                                          child: Text("${lineRows[idx]['totalSku']}", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                              Row(
                                children: [
                                  _blueHeaderBox("Total SKU", 6),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 3,
                                    child: Container(
                                      height: 32,
                                      alignment: Alignment.center,
                                      color: Colors.white,
                                      child: Text("$sumSku", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Text("* Pengaturan ini akan ter resset pada hari beikutnya.", style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic)),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, minimumSize: const Size(85, 34)),
                                    onPressed: _initSetting,
                                    child: const Text("Cancel", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1DB954), foregroundColor: Colors.white, minimumSize: const Size(85, 34)),
                                    onPressed: isSavingLines ? null : _saveLines,
                                    child: Text(isSavingLines ? "..." : "Update", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _blueHeaderBox(String title, int flex) {
    return Expanded(
      flex: flex,
      child: Container(
        height: 28,
        alignment: Alignment.center,
        color: const Color(0xFF145E82),
        child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
