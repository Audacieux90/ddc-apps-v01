import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:intl/intl.dart';
import 'api_service.dart';

void main() {
  runApp(const DdcApp());
}

class DdcApp extends StatelessWidget {
  const DdcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DDC Apps V.01',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF1565C0),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F6F9),
      ),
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
    _checkSession();
  }

  Future<void> _checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    final staffId = prefs.getString('staffId');
    if (!mounted) return;
    if (staffId != null && staffId.isNotEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;

  Future<void> _doLogin() async {
    if (_userCtrl.text.trim().isEmpty || _passCtrl.text.trim().isEmpty) {
      _showMsg("Username dan Password wajib diisi");
      return;
    }
    setState(() => _isLoading = true);
    final res = await ApiService.postRequest({
      "action": "login",
      "username": _userCtrl.text.trim(),
      "password": _passCtrl.text.trim(),
    });
    setState(() => _isLoading = false);

    if (res["status"] == "success") {
      final user = res["user"];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("staffId", user["staffId"] ?? "");
      await prefs.setString("name", user["name"] ?? "");
      await prefs.setString("department", user["department"] ?? "");
      await prefs.setString("username", user["username"] ?? "");
      await prefs.setString("photoUrl", user["photoUrl"] ?? "");
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } else {
      _showMsg(res["message"] ?? "Login gagal");
    }
  }

  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _openForgotPassword() {
    final idCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool loading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text("Forgot Password"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: idCtrl,
                  decoration: const InputDecoration(labelText: "Staff ID", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: newPassCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: "New Password", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirmCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: "Confirm New Password", border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
            ElevatedButton(
              onPressed: loading
                  ? null
                  : () async {
                      if (idCtrl.text.trim().isEmpty || newPassCtrl.text.isEmpty) {
                        _showMsg("Lengkapi semua kolom");
                        return;
                      }
                      if (newPassCtrl.text != confirmCtrl.text) {
                        _showMsg("Konfirmasi password tidak cocok");
                        return;
                      }
                      setDialogState(() => loading = true);
                      final res = await ApiService.postRequest({
                        "action": "resetPassword",
                        "staffId": idCtrl.text.trim(),
                        "newPassword": newPassCtrl.text.trim(),
                      });
                      setDialogState(() => loading = false);
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      _showMsg(res["message"] ?? "");
                    },
              child: loading
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text("Reset"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.inventory_2_rounded, size: 64, color: Color(0xFF1565C0)),
                  const SizedBox(height: 12),
                  const Text("DDC Apps V.01", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const Text("Daily Cycle Count IC & QA - PSG", style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _userCtrl,
                    decoration: const InputDecoration(
                      labelText: "Username",
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: "Password",
                      prefixIcon: const Icon(Icons.lock),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _openForgotPassword,
                      child: const Text("Forgot Password?"),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1565C0),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _isLoading ? null : _doLogin,
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("LOGIN", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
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
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String staffId = "";
  String name = "";
  String department = "";
  String photoUrl = "";
  bool isLoading = true;

  Map<String, dynamic> staffSummary = {};
  List<dynamic> dailyTasks = [];
  List<dynamic> monthlyLines = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    staffId = prefs.getString("staffId") ?? "";
    name = prefs.getString("name") ?? "";
    department = prefs.getString("department") ?? "";
    photoUrl = prefs.getString("photoUrl") ?? "";

    final res = await ApiService.postRequest({
      "action": "getDashboard",
      "staffId": staffId,
    });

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

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final todayFormatted = DateFormat('EEEE, dd MMM yyyy').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard DDC", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1565C0),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      drawer: _buildSidebar(),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: Colors.blue.shade100,
                        backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                        child: photoUrl.isEmpty ? const Icon(Icons.person, size: 36, color: Color(0xFF1565C0)) : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text("ID: $staffId | $department", style: const TextStyle(color: Colors.black87)),
                            const SizedBox(height: 4),
                            Text(todayFormatted, style: const TextStyle(color: Colors.blueGrey, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (isLoading)
                const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
              else ...[
                const Text("1. Monthly Monitoring Staff", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Card(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(Colors.blue.shade50),
                      columns: const [
                        DataColumn(label: Text("Gang TA")),
                        DataColumn(label: Text("DCC IC")),
                        DataColumn(label: Text("DCC QA")),
                        DataColumn(label: Text("Rokok")),
                        DataColumn(label: Text("Khusus")),
                        DataColumn(label: Text("Total", style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                      rows: [
                        DataRow(cells: [
                          DataCell(Text("${staffSummary['gangTa'] ?? 0}")),
                          DataCell(Text("${staffSummary['dccIc'] ?? 0}")),
                          DataCell(Text("${staffSummary['dccQa'] ?? 0}")),
                          DataCell(Text("${staffSummary['dccRokok'] ?? 0}")),
                          DataCell(Text("${staffSummary['dccKhusus'] ?? 0}")),
                          DataCell(Text("${staffSummary['total'] ?? 0}", style: const TextStyle(fontWeight: FontWeight.bold))),
                        ]),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text("2. Daily Monitoring Task", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Card(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(Colors.blue.shade50),
                      columns: const [
                        DataColumn(label: Text("No")),
                        DataColumn(label: Text("Task")),
                        DataColumn(label: Text("Total SKU")),
                        DataColumn(label: Text("Completed")),
                        DataColumn(label: Text("%")),
                      ],
                      rows: dailyTasks.map((t) {
                        return DataRow(cells: [
                          DataCell(Text("${t['no']}")),
                          DataCell(Text("${t['task']}")),
                          DataCell(Text("${t['totalSku']}")),
                          DataCell(Text("${t['completed']}")),
                          DataCell(Text("${t['percent']}", style: const TextStyle(fontWeight: FontWeight.bold))),
                        ]);
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text("3. Monthly Monitoring Line", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Card(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(Colors.blue.shade50),
                      columns: const [
                        DataColumn(label: Text("No")),
                        DataColumn(label: Text("Line")),
                        DataColumn(label: Text("Total SKU")),
                        DataColumn(label: Text("Counted")),
                        DataColumn(label: Text("%")),
                      ],
                      rows: monthlyLines.map((l) {
                        return DataRow(cells: [
                          DataCell(Text("${l['no']}")),
                          DataCell(Text("${l['line']}")),
                          DataCell(Text("${l['totalSku']}")),
                          DataCell(Text("${l['counted']}")),
                          DataCell(Text("${l['percent']}", style: const TextStyle(fontWeight: FontWeight.bold))),
                        ]);
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF1565C0)),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
              child: photoUrl.isEmpty ? const Icon(Icons.person, size: 36, color: Color(0xFF1565C0)) : null,
            ),
            accountName: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: Text("$staffId • $department"),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  leading: const Icon(Icons.dashboard),
                  title: const Text("Dashboard"),
                  onTap: () => Navigator.pop(context),
                ),
                ListTile(
                  leading: const Icon(Icons.settings),
                  title: const Text("Setting"),
                  onTap: () async {
                    Navigator.pop(context);
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingScreen()));
                    _loadData();
                  },
                ),
                const Divider(),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Text("TASK MENU", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
),
_taskDrawerItem("DCC List Gang TA"),
if (department == "Inventory Control") _taskDrawerItem("DCC IC"),
if (department == "Quality Assurance") _taskDrawerItem("DCC QA"),
_taskDrawerItem("DCC Rokok"),
_taskDrawerItem("DCC Khusus"),
const Divider(),
ListTile(
leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
title: const Text("Print Report"),
onTap: () {
Navigator.pop(context);
Navigator.push(context, MaterialPageRoute(builder: (_) => const PrintReportScreen()));
},
),
],
),
),
const Divider(),
ListTile(
leading: const Icon(Icons.logout, color: Colors.red),
title: const Text("Log Out", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
onTap: _logout,
),
],
),
);
}
Widget _taskDrawerItem(String taskType) {
return ListTile(
leading: const Icon(Icons.assignment_turned_in_outlined, color: Color(0xFF1565C0)),
title: Text(taskType),
onTap: () async {
Navigator.pop(context);
await Navigator.push(
context,
MaterialPageRoute(builder: (_) => TaskListScreen(taskType: taskType)),
);
_loadData();
},
);
}
}
class SettingScreen extends StatefulWidget {
const SettingScreen({super.key});
@override
State<SettingScreen> createState() => _SettingScreenState();
}
class _SettingScreenState extends State<SettingScreen> {
final _nameCtrl = TextEditingController();
String staffId = "";
String department = "";
String photoUrl = "";
String? _newPhotoBase64;
bool isSavingProfile = false;
bool isLoadingLines = true;
bool isSavingLines = false;
final List<String> lineOptions = [
"", "Line 1", "Line 2", "Line 3", "Line 4", "Line 5",
"Line 6", "Line 7", "Line 8", "Line 9", "Line 10",
"Line 11", "Line 12", "Line 13", "Line 14", "Line 15",
"Rokok", "Chiller", "Freezer", "Produce"
];
final List<String> underOptions = ["", "5", "4", "3", "2", "1"];
List<Map<String, dynamic>> lineRows = List.generate(5, (_) => {"line": "", "under": "", "totalSku": 0});
@override
void initState() {
super.initState();
_initSetting();
}
Future _initSetting() async {
final prefs = await SharedPreferences.getInstance();
staffId = prefs.getString("staffId") ?? "";
department = prefs.getString("department") ?? "";
photoUrl = prefs.getString("photoUrl") ?? "";
_nameCtrl.text = prefs.getString("name") ?? "";
final res = await ApiService.postRequest({
"action": "getLineSetting",
"department": department,
});
if (mounted) {
setState(() {
isLoadingLines = false;
if (res["status"] == "success" && res["rows"] != null) {
final fetched = List<Map<String, dynamic>>.from(res["rows"]);
for (int i = 0; i < 5 && i < fetched.length; i++) {
lineRows[i] = fetched[i];
}
}
});
}
}
Future _pickProfilePhoto() async {
final picker = ImagePicker();
final picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 600, imageQuality: 70);
if (picked != null) {
final bytes = await picked.readAsBytes();
if (bytes.lengthInBytes > 512000) {
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ukuran foto maksimal 500 KB!")));
return;
}
setState(() {
_newPhotoBase64 = base64Encode(bytes);
});
}
}
Future _saveProfile() async {
setState(() => isSavingProfile = true);
final res = await ApiService.postRequest({
"action": "updateProfile",
"staffId": staffId,
"newName": _nameCtrl.text.trim(),
"photoBase64": _newPhotoBase64 ?? "",
"fileName": "${staffId}${DateTime.now().millisecondsSinceEpoch}.jpg",
});
setState(() => isSavingProfile = false);
if (res["status"] == "success") {
final prefs = await SharedPreferences.getInstance();
await prefs.setString("name", res["name"] ?? _nameCtrl.text.trim());
await prefs.setString("photoUrl", res["photoUrl"] ?? photoUrl);
setState(() {
photoUrl = res["photoUrl"] ?? photoUrl;
_newPhotoBase64 = null;
});
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profil berhasil diperbarui!")));
} else {
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res["message"] ?? "Gagal update profil")));
}
}
Future _saveLineSettings() async {
setState(() => isSavingLines = true);
final res = await ApiService.postRequest({
"action": "saveLineSetting",
"department": department,
"rows": lineRows,
});
setState(() => isSavingLines = false);
if (res["status"] == "success") {
setState(() {
final fetched = List<Map<String, dynamic>>.from(res["rows"]);
for (int i = 0; i < 5 && i < fetched.length; i++) {
lineRows[i] = fetched[i];
}
});
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Setting DCC by Line tersimpan!")));
}
}
@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text("Setting", style: TextStyle(color: Colors.white)),
backgroundColor: const Color(0xFF1565C0),
iconTheme: const IconThemeData(color: Colors.white),
),
body: SingleChildScrollView(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text("Pengaturan Profil", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
const SizedBox(height: 8),
Card(
child: Padding(
padding: const EdgeInsets.all(16),
child: Column(
children: [
GestureDetector(
onTap: _pickProfilePhoto,
child: CircleAvatar(
radius: 40,
backgroundColor: Colors.blue.shade100,
backgroundImage: _newPhotoBase64 != null
? MemoryImage(base64Decode(_newPhotoBase64!))
: (photoUrl.isNotEmpty ? NetworkImage(photoUrl) as ImageProvider : null),
child: (_newPhotoBase64 == null && photoUrl.isEmpty)
? const Icon(Icons.camera_alt, size: 32)
: null,
),
),
const SizedBox(height: 6),
const Text("Ketuk foto untuk ganti (Maks. 500 KB)", style: TextStyle(fontSize: 12, color: Colors.grey)),
const SizedBox(height: 12),
TextField(
controller: _nameCtrl,
decoration: const InputDecoration(labelText: "Nama Lengkap", border: OutlineInputBorder()),
),
const SizedBox(height: 12),
SizedBox(
width: double.infinity,
child: ElevatedButton(
onPressed: isSavingProfile ? null : _saveProfile,
child: isSavingProfile ? const CircularProgressIndicator() : const Text("Simpan Profil"),
),
),
],
),
),
),
const SizedBox(height: 20),
Text("Setting DCC by Line ($department)", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
const SizedBox(height: 8),
Card(
child: Padding(
padding: const EdgeInsets.all(12),
child: isLoadingLines
? const Center(child: CircularProgressIndicator())
: Column(
children: [
const Row(
children: [
Expanded(flex: 3, child: Text("Line", style: TextStyle(fontWeight: FontWeight.bold))),
SizedBox(width: 8),
Expanded(flex: 2, child: Text("Under", style: TextStyle(fontWeight: FontWeight.bold))),
SizedBox(width: 8),
Expanded(flex: 2, child: Text("Total SKU", style: TextStyle(fontWeight: FontWeight.bold))),
],
),
const Divider(),
...List.generate(5, (idx) {
final currentLine = lineRows[idx]["line"].toString();
final currentUnder = lineRows[idx]["under"].toString();
return Padding(
padding: const EdgeInsets.symmetric(vertical: 4),
child: Row(
children: [
Expanded(
flex: 3,
child: DropdownButtonFormField<String>(
value: lineOptions.contains(currentLine) ? currentLine : "",
isExpanded: true,
decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 8), border: OutlineInputBorder()),
items: lineOptions.map((e) => DropdownMenuItem(value: e, child: Text(e.isEmpty ? "-" : e, style: const TextStyle(fontSize: 13)))).toList(),
onChanged: (val) => setState(() => lineRows[idx]["line"] = val ?? ""),
),
),
const SizedBox(width: 8),
Expanded(
flex: 2,
child: DropdownButtonFormField<String>(
value: underOptions.contains(currentUnder) ? currentUnder : "",
isExpanded: true,
decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 8), border: OutlineInputBorder()),
items: underOptions.map((e) => DropdownMenuItem(value: e, child: Text(e.isEmpty ? "-" : e, style: const TextStyle(fontSize: 13)))).toList(),
onChanged: (val) => setState(() => lineRows[idx]["under"] = val ?? ""),
),
),
const SizedBox(width: 8),
Expanded(
flex: 2,
child: Container(
padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(4)),
child: Text("${lineRows[idx]['totalSku']}", textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
),
),
],
),
);
}),
const SizedBox(height: 12),
SizedBox(
width: double.infinity,
child: ElevatedButton(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white),
onPressed: isSavingLines ? null : _saveLineSettings,
child: isSavingLines ? const CircularProgressIndicator(color: Colors.white) : const Text("Simpan Setting Line"),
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
}

class TaskListScreen extends StatefulWidget {
  final String taskType;
  const TaskListScreen({super.key, required this.taskType});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  List<dynamic> allTasks = [];
  List<dynamic> filteredTasks = [];
  bool isLoading = true;
  String searchQuery = "";
  String selectedLine = "ALL";
  String selectedStatus = "ALL";

  @override
  void initState() {
    super.initState();
    _fetchTasks();
  }

  Future<void> _fetchTasks() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final dept = prefs.getString("department") ?? "";

    final res = await ApiService.postRequest({
      "action": "getTasks",
      "taskType": widget.taskType,
      "department": dept,
    });

    if (mounted) {
      setState(() {
        isLoading = false;
        if (res["status"] == "success") {
          allTasks = res["tasks"] ?? [];
          _applyFilter();
        }
      });
    }
  }

  void _applyFilter() {
    setState(() {
      filteredTasks = allTasks.where((item) {
        final matchSearch = item["skuNumber"].toString().toLowerCase().contains(searchQuery.toLowerCase()) ||
            item["productName"].toString().toLowerCase().contains(searchQuery.toLowerCase());
        final matchLine = selectedLine == "ALL" || item["line"].toString() == selectedLine;
        final isDone = item["isCompleted"] == true;
        final matchStatus = selectedStatus == "ALL" ||
            (selectedStatus == "COMPLETED" && isDone) ||
            (selectedStatus == "PENDING" && !isDone);
        return matchSearch && matchLine && matchStatus;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final lines = ["ALL", ...allTasks.map((e) => e["line"].toString()).toSet()];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.taskType, style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1565C0),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchTasks)],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: "Cari SKU atau Nama Produk...",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (val) {
                    searchQuery = val;
                    _applyFilter();
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: lines.contains(selectedLine) ? selectedLine : "ALL",
                        decoration: const InputDecoration(labelText: "Filter Line", border: OutlineInputBorder(), isDense: true),
                        items: lines.map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
                        onChanged: (val) {
                          selectedLine = val ?? "ALL";
                          _applyFilter();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedStatus,
                        decoration: const InputDecoration(labelText: "Status", border: OutlineInputBorder(), isDense: true),
                        items: const [
                          DropdownMenuItem(value: "ALL", child: Text("Semua")),
                          DropdownMenuItem(value: "PENDING", child: Text("Belum (Merah)")),
                          DropdownMenuItem(value: "COMPLETED", child: Text("Selesai (Hijau)")),
                        ],
                        onChanged: (val) {
                          selectedStatus = val ?? "ALL";
                          _applyFilter();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredTasks.isEmpty
                    ? const Center(child: Text("Tidak ada data produk"))
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: filteredTasks.length,
                        itemBuilder: (ctx, i) {
                          final item = filteredTasks[i];
                          final isDone = item["isCompleted"] == true;
                          return Card(
                            color: isDone ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(color: isDone ? Colors.green : Colors.red.shade300, width: 1.5),
                            ),
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              title: Text(item["productName"], style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  "SKU: ${item['skuNumber']}\nRack: ${item['rackName']} • ${item['line']} • ${item['productTypeName']}",
                                ),
                              ),
                              trailing: Icon(
                                isDone ? Icons.check_circle : Icons.edit_note,
                                color: isDone ? Colors.green : Colors.red,
                                size: 30,
                              ),
                              onTap: () async {
                                final submitted = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => StockOpnameEditScreen(taskType: widget.taskType, item: item),
                                  ),
                                );
                                if (submitted == true) {
                                  _fetchTasks();
                                }
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class StockOpnameEditScreen extends StatefulWidget {
  final String taskType;
  final Map<String, dynamic> item;
  const StockOpnameEditScreen({super.key, required this.taskType, required this.item});

  @override
  State<StockOpnameEditScreen> createState() => _StockOpnameEditScreenState();
}

class _StockOpnameEditScreenState extends State<StockOpnameEditScreen> {
  String slocStatus = "Belum Scan";
  String skuStatus = "Belum Scan";
  final _goodCtrl = TextEditingController();
  final _badCtrl = TextEditingController(text: "0");
  final _reasonUnmatchCtrl = TextEditingController();
  final _reasonGapCtrl = TextEditingController();

  String? unmatchPhotoBase64;
  String? gapPhotoBase64;
  bool isSubmitting = false;

  int get goodQty => int.tryParse(_goodCtrl.text) ?? 0;
  int get badQty => int.tryParse(_badCtrl.text) ?? 0;
  int get sysAvail => (widget.item["available"] as num).toInt();
  int get sysBad => (widget.item["badSystem"] as num).toInt();
  int get ldp => (widget.item["ldp"] as num).toInt();
  int get lbh => (widget.item["lbh"] as num).toInt();

  int get gap => (goodQty + badQty) - (sysAvail + sysBad + ldp + lbh);

  bool get needUnmatchEvidence => slocStatus == "Unmatch";
  bool get needGapOrBadEvidence => gap != 0 || badQty > 0;

  Future<void> _scanBarcode(bool isSloc) async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => BarcodeScannerPage(title: isSloc ? "Scan Barcode SLOC / Rack" : "Scan Barcode SKU Produk"),
      ),
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        if (isSloc) {
          final targetRack = widget.item["rackName"].toString().trim().toLowerCase();
          slocStatus = (result.trim().toLowerCase() == targetRack) ? "Match" : "Unmatch";
        } else {
          final targetSku = widget.item["skuNumber"].toString().trim().toLowerCase();
          if (result.trim().toLowerCase() == targetSku) {
            skuStatus = "Valid";
          } else {
            skuStatus = "Tidak Sesuai ($result)";
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("SKU tidak sesuai dengan produk yang dipilih!"), backgroundColor: Colors.red),
            );
          }
        }
      });
    }
  }

  Future<void> _takeCameraPhoto(bool isUnmatch) async {
    final picker = ImagePicker();
    final photo = await picker.pickImage(source: ImageSource.camera, maxWidth: 800, imageQuality: 70);
    if (photo != null) {
      final bytes = await photo.readAsBytes();
      setState(() {
        if (isUnmatch) {
          unmatchPhotoBase64 = base64Encode(bytes);
        } else {
          gapPhotoBase64 = base64Encode(bytes);
        }
      });
    }
    }
    
Future _submit() async {
if (slocStatus == "Belum Scan") {
_alert("Harap scan SLOC / Rack terlebih dahulu!");
return;
}
if (skuStatus != "Valid") {
_alert("Harap scan SKU produk dengan benar!");
return;
}
if (_goodCtrl.text.trim().isEmpty) {
_alert("Kolom Qty Good wajib diisi!");
return;
}
if (needUnmatchEvidence) {
if (_reasonUnmatchCtrl.text.trim().isEmpty || unmatchPhotoBase64 == null) {
_alert("SLOC Unmatch! Wajib mengisi alasan dan mengambil foto kamera.");
return;
}
}
if (needGapOrBadEvidence) {
if (_reasonGapCtrl.text.trim().isEmpty || gapPhotoBase64 == null) {
_alert("Terdapat Gap / Bad! Wajib mengisi alasan dan mengambil foto kamera.");
return;
}
}
setState(() => isSubmitting = true);
final prefs = await SharedPreferences.getInstance();
final res = await ApiService.postRequest({
"action": "submitTask",
"staffId": prefs.getString("staffId") ?? "",
"typeDcc": widget.taskType,
"department": prefs.getString("department") ?? "",
"skuNumber": widget.item["skuNumber"],
"productName": widget.item["productName"],
"productTypeName": widget.item["productTypeName"],
"rackName": widget.item["rackName"],
"line": widget.item["line"],
"available": sysAvail,
"badSystem": sysBad,
"ldp": ldp,
"lbh": lbh,
"goodInput": goodQty,
"badInput": badQty,
"slocAccuracy": slocStatus,
"gap": gap,
"reasonUnmatch": _reasonUnmatchCtrl.text.trim(),
"unmatchPhotoBase64": unmatchPhotoBase64 ?? "",
"reasonGap": _reasonGapCtrl.text.trim(),
"gapPhotoBase64": gapPhotoBase64 ?? "",
});
setState(() => isSubmitting = false);
if (!mounted) return;
if (res["status"] == "success") {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text("Data DCC berhasil disimpan!"), backgroundColor: Colors.green),
);
Navigator.pop(context, true);
} else {
_alert(res["message"] ?? "Gagal menyimpan data");
}
}
void _alert(String msg) {
ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
}
@override
Widget build(BuildContext context) {
final item = widget.item;
return Scaffold(
appBar: AppBar(
title: const Text("Input Stock Opname", style: TextStyle(color: Colors.white)),
backgroundColor: const Color(0xFF1565C0),
iconTheme: const IconThemeData(color: Colors.white),
),
body: SingleChildScrollView(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Card(
child: Padding(
padding: const EdgeInsets.all(14),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(item["productName"], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
const Divider(),
Text("SKU: ${item['skuNumber']}  |  Type: ${item['productTypeName']}"),
Text("Rack: ${item['rackName']}  |  Line: ${item['line']}"),
const SizedBox(height: 8),
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
_chipInfo("Avail", "$sysAvail"),
_chipInfo("Bad Sys", "$sysBad"),
_chipInfo("LDP", "$ldp"),
_chipInfo("LBH", "$lbh"),
],
),
],
),
),
),
const SizedBox(height: 12),
Card(
child: Padding(
padding: const EdgeInsets.all(14),
child: Column(
children: [
Row(
children: [
Expanded(
child: ElevatedButton.icon(
icon: const Icon(Icons.qr_code_scanner),
label: const Text("Scan SLOC"),
onPressed: () => _scanBarcode(true),
),
),
const SizedBox(width: 12),
Text(
slocStatus,
style: TextStyle(
fontWeight: FontWeight.bold,
color: slocStatus == "Match" ? Colors.green : (slocStatus == "Unmatch" ? Colors.red : Colors.grey),
),
),
],
),
const SizedBox(height: 8),
Row(
children: [
Expanded(
child: ElevatedButton.icon(
icon: const Icon(Icons.barcode_reader),
label: const Text("Scan SKU"),
onPressed: () => _scanBarcode(false),
),
),
const SizedBox(width: 12),
Text(
skuStatus,
style: TextStyle(
fontWeight: FontWeight.bold,
color: skuStatus == "Valid" ? Colors.green : Colors.red,
),
),
],
),
],
),
),
),
const SizedBox(height: 12),
Card(
child: Padding(
padding: const EdgeInsets.all(14),
child: Column(
children: [
Row(
children: [
Expanded(
child: TextField(
controller: _goodCtrl,
keyboardType: TextInputType.number,
decoration: const InputDecoration(labelText: "Qty Good *", border: OutlineInputBorder()),
onChanged: (_) => setState(() {}),
),
),
const SizedBox(width: 12),
Expanded(
child: TextField(
controller: _badCtrl,
keyboardType: TextInputType.number,
decoration: const InputDecoration(labelText: "Qty Bad", border: OutlineInputBorder()),
onChanged: (_) => setState(() {}),
),
),
],
),
const SizedBox(height: 12),
Container(
width: double.infinity,
padding: const EdgeInsets.all(12),
decoration: BoxDecoration(
color: gap == 0 ? Colors.green.shade50 : Colors.red.shade50,
borderRadius: BorderRadius.circular(8),
),
child: Text(
"Selisih (Gap): $gap",
textAlign: TextAlign.center,
style: TextStyle(
fontSize: 16,
fontWeight: FontWeight.bold,
color: gap == 0 ? Colors.green.shade800 : Colors.red.shade800,
),
),
),
],
),
),
),
if (needUnmatchEvidence) ...[
const SizedBox(height: 12),
Card(
color: Colors.orange.shade50,
child: Padding(
padding: const EdgeInsets.all(14),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text("Bukti SLOC Unmatch (Wajib)", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange)),
const SizedBox(height: 8),
TextField(
controller: _reasonUnmatchCtrl,
decoration: const InputDecoration(labelText: "Alasan Unmatch SLOC *", border: OutlineInputBorder(), fillColor: Colors.white, filled: true),
),
const SizedBox(height: 8),
ElevatedButton.icon(
icon: const Icon(Icons.camera_alt),
label: Text(unmatchPhotoBase64 == null ? "Ambil Foto Bukti Unmatch *" : "Foto Unmatch Tersimpan (Ulangi)"),
onPressed: () => _takeCameraPhoto(true),
),
],
),
),
),
],
if (needGapOrBadEvidence) ...[
const SizedBox(height: 12),
Card(
color: Colors.red.shade50,
child: Padding(
padding: const EdgeInsets.all(14),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text("Bukti Gap / Barang Bad (Wajib)", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
const SizedBox(height: 8),
TextField(
controller: _reasonGapCtrl,
decoration: const InputDecoration(labelText: "Alasan Gap / Bad *", border: OutlineInputBorder(), fillColor: Colors.white, filled: true),
),
const SizedBox(height: 8),
ElevatedButton.icon(
icon: const Icon(Icons.camera_alt),
label: Text(gapPhotoBase64 == null ? "Ambil Foto Bukti Gap/Bad *" : "Foto Gap/Bad Tersimpan (Ulangi)"),
onPressed: () => _takeCameraPhoto(false),
),
],
),
),
),
],
const SizedBox(height: 20),
SizedBox(
width: double.infinity,
height: 50,
child: ElevatedButton(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white),
onPressed: isSubmitting ? null : _submit,
child: isSubmitting
? const CircularProgressIndicator(color: Colors.white)
: const Text("SUBMIT DATA", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
),
),
],
),
),
);
}
Widget _chipInfo(String label, String val) {
return Container(
padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
child: Column(
children: [
Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
Text(val, style: const TextStyle(fontWeight: FontWeight.bold)),
],
),
);
}
}
class BarcodeScannerPage extends StatelessWidget {
final String title;
const BarcodeScannerPage({super.key, required this.title});
@override
Widget build(BuildContext context) {
bool scanned = false;
return Scaffold(
appBar: AppBar(title: Text(title)),
body: MobileScanner(
onDetect: (capture) {
if (scanned) return;
final barcodes = capture.barcodes;
if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
scanned = true;
Navigator.pop(context, barcodes.first.rawValue);
}
},
),
);
}
}
class PrintReportScreen extends StatefulWidget {
const PrintReportScreen({super.key});
@override
State<PrintReportScreen> createState() => _PrintReportScreenState();
}
class _PrintReportScreenState extends State<PrintReportScreen> {
String selectedReport = "DCC List Gang TA";
Uint8List? pdfBytes;
bool isLoading = false;
final List<String> reportTypes = [
"DCC List Gang TA",
"DCC IC",
"DCC QA",
"DCC Rokok",
"DCC Khusus",
];
Future _generatePdf() async {
setState(() {
isLoading = true;
pdfBytes = null;
});
final prefs = await SharedPreferences.getInstance();
final staffId = prefs.getString("staffId") ?? "";
final res = await ApiService.postRequest({
"action": "getReportPdf",
"reportType": selectedReport,
"staffId": staffId,
});
if (mounted) {
setState(() {
isLoading = false;
if (res["status"] == "success" && res["pdfBase64"] != null) {
pdfBytes = base64Decode(res["pdfBase64"]);
} else {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text(res["message"] ?? "Gagal memuat PDF")),
);
}
});
}
}
@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text("Print Report DCC", style: TextStyle(color: Colors.white)),
backgroundColor: const Color(0xFF1565C0),
iconTheme: const IconThemeData(color: Colors.white),
),
body: Column(
children: [
Padding(
padding: const EdgeInsets.all(12),
child: Row(
children: [
Expanded(
child: DropdownButtonFormField<String>(
value: selectedReport,
decoration: const InputDecoration(labelText: "Pilih Jenis Report", border: OutlineInputBorder()),
items: reportTypes.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
onChanged: (val) => setState(() => selectedReport = val!),
),
),
const SizedBox(width: 10),
ElevatedButton(
style: ElevatedButton.styleFrom(
backgroundColor: const Color(0xFF1565C0),
foregroundColor: Colors.white,
padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
),
onPressed: isLoading ? null : _generatePdf,
child: const Text("Tampilkan"),
),
],
),
),
Expanded(
child: isLoading
? const Center(child: CircularProgressIndicator())
: pdfBytes != null
? SfPdfViewer.memory(pdfBytes!)
: const Center(child: Text("Pilih jenis report lalu tekan Tampilkan")),
),
],
),
);
}
}
