import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image/image.dart' as img;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'api_service.dart';
import 'pdf_downloader.dart';
import 'ui_theme.dart';

// 1. LIST TASK (KARTU HIJAU / MERAH + FITUR SORTIR)
class TaskListScreen extends StatefulWidget {
  final String taskType;
  const TaskListScreen({super.key, required this.taskType});
  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  List<dynamic> tasks = [];
  bool isLoading = true;
  String staffId = "", name = "", department = "", photoUrl = "";

  // State untuk Sortir
  String _sortBy = "rackName"; // 'rackName', 'productName', 'skuNumber'
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  void _applySort() {
    tasks.sort((a, b) {
      final valA = (a[_sortBy] ?? "").toString().trim().toLowerCase();
      final valB = (b[_sortBy] ?? "").toString().trim().toLowerCase();
      final cmp = valA.compareTo(valB);
      return _sortAscending ? cmp : -cmp;
    });
  }

  Future<void> _fetch() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    staffId = prefs.getString("staffId") ?? "";
    name = prefs.getString("name") ?? "";
    department = prefs.getString("department") ?? "";
    photoUrl = prefs.getString("photoUrl") ?? "";

    final res = await ApiService.postRequest({"action": "getTasks", "taskType": widget.taskType, "department": department});
    if (mounted) {
      setState(() {
        isLoading = false;
        if (res["status"] == "success") {
          tasks = res["tasks"] ?? [];
          _applySort();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final int doneCount = tasks.where((e) => e["isCompleted"] == true).length;
    final int totalCount = tasks.length;

    return Scaffold(
      key: _scaffoldKey,
      drawer: CustomGlassSidebar(name: name, department: department, staffId: staffId, photoUrl: photoUrl, onRefreshParent: _fetch),
      body: AppBackground(
        child: Column(
          children: [
            TaskProgressHeader(
              title: widget.taskType,
              completed: doneCount,
              total: totalCount,
              onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            // BARIS SORTIR (RACK NAME / PRODUCT NAME / SKU NUMBER)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF19B5FE), width: 1.5),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.sort, size: 18, color: Color(0xFF062467)),
                    const SizedBox(width: 6),
                    const Text("Sort:", style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF062467))),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _sortBy,
                          isExpanded: true,
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Colors.black87),
                          items: const [
                            DropdownMenuItem(value: "rackName", child: Text("Rack Name")),
                            DropdownMenuItem(value: "productName", child: Text("Product Name")),
                            DropdownMenuItem(value: "skuNumber", child: Text("SKU Number")),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _sortBy = val;
                                _applySort();
                              });
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _sortAscending = !_sortAscending;
                          _applySort();
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF062467),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              _sortAscending ? "A-Z" : "Z-A",
                              style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : RefreshIndicator(
                      onRefresh: _fetch,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(14, 2, 14, 20),
                        itemCount: tasks.length,
                        itemBuilder: (ctx, i) {
                          final item = tasks[i];
                          final bool done = item["isCompleted"] == true;
                          final Color statusColor = done ? const Color(0xFF00E676) : const Color(0xFFFF1744);
                          final Color btnColor = done ? const Color(0xFF00E676) : const Color(0xFFD50000);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.75),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: statusColor, width: 2.5),
                            ),
                            child: IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text("${item['skuNumber']}", style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Colors.black)),
                                              Text(done ? "Completed" : "Pending", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: statusColor)),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text("${item['productName']}", maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
                                          const SizedBox(height: 6),
                                          Text("${item['rackName']}", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () async {
                                      final ok = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => StockOpnameEditScreen(
                                            taskType: widget.taskType,
                                            item: item,
                                            completedCount: doneCount,
                                            totalCount: totalCount,
                                          ),
                                        ),
                                      );
                                      if (ok == true) {
                                        setState(() {
                                          tasks[i]["isCompleted"] = true;
                                        });
                                      }
                                    },
                                    child: Container(
                                      width: 66,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: btnColor,
                                        borderRadius: const BorderRadius.only(topRight: Radius.circular(11), bottomRight: Radius.circular(11)),
                                      ),
                                      child: const Text("Edit", style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// 2. HALAMAN EDIT STOCK OPNAME SESUAI MOCKUP
class StockOpnameEditScreen extends StatefulWidget {
  final String taskType;
  final Map<String, dynamic> item;
  final int completedCount;
  final int totalCount;

  const StockOpnameEditScreen({super.key, required this.taskType, required this.item, required this.completedCount, required this.totalCount});

  @override
  State<StockOpnameEditScreen> createState() => _StockOpnameEditScreenState();
}

class _StockOpnameEditScreenState extends State<StockOpnameEditScreen> {
  final _slocCtrl = TextEditingController();
  final _skuCtrl = TextEditingController();
  String get scannedSloc => _slocCtrl.text;
  String get scannedSku => _skuCtrl.text;
  final _goodCtrl = TextEditingController();
  final _badCtrl = TextEditingController(text: "0");
  final _reasonUnmatchCtrl = TextEditingController();
  final _reasonGapCtrl = TextEditingController();
  String? unmatchPhoto, gapPhoto;
  bool isSubmitting = false;

  int get goodQty => int.tryParse(_goodCtrl.text) ?? 0;
  int get badQty => int.tryParse(_badCtrl.text) ?? 0;
  int get sysAvail => (widget.item["available"] as num).toInt();
  int get sysBad => (widget.item["badSystem"] as num).toInt();
  int get ldp => (widget.item["ldp"] as num).toInt();
  int get lbh => (widget.item["lbh"] as num).toInt();

  int get gap => (goodQty + badQty) - sysAvail;

  String get slocAccuracy {
    if (scannedSloc.isEmpty && scannedSku.isEmpty) return "";
    final rackOk = scannedSloc.trim().toLowerCase() == widget.item["rackName"].toString().trim().toLowerCase();
    final cleanScannedSku = scannedSku.split(';').first.trim().toLowerCase();
    final skuOk = cleanScannedSku.isEmpty || cleanScannedSku == widget.item["skuNumber"].toString().trim().toLowerCase();
    return (rackOk && skuOk) ? "Match" : "Unmatch";
  }

  Future<void> _openScanner(bool isSloc) async {
    final res = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => CustomBarcodeScannerScreen(title: isSloc ? "Scan SLOC" : "Scan SKU")));
    if (res != null && res.isNotEmpty) {
      setState(() {
        if (isSloc) {
          _slocCtrl.text = res.trim();
        } else {
          _skuCtrl.text = res.split(';').first.trim();
        }
      });
    }
  }

  Future<String> _getCurrentLocationText() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return "Lokasi GPS Nonaktif";

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return "Izin Lokasi Ditolak";
      }
      if (permission == LocationPermission.deniedForever) {
        return "Izin Lokasi Diblokir";
      }

      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 6),
      );

      if (!kIsWeb) {
        List<Placemark> placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          final parts = <String?>[
            p.street,
            p.subLocality,
            p.locality,
            p.subAdministrativeArea,
          ].where((e) => e != null && e.trim().isNotEmpty).toList();
          if (parts.isNotEmpty) return parts.join(", ");
        }
      }
      return "${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}";
    } catch (_) {
      return "HUB PSG (Lokasi tidak terdeteksi)";
    }
  }

  Future<void> _takePhoto(bool isUnmatch) async {
    final p = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 480, imageQuality: 50);
    if (p == null) return;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Memproses timestamp & lokasi foto..."), duration: Duration(seconds: 2)),
      );
    }

    final rawBytes = await p.readAsBytes();
    final locationText = await _getCurrentLocationText();
    final timeText = DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now());

    final decoded = img.decodeImage(rawBytes);
    Uint8List finalBytes = rawBytes;

    if (decoded != null) {
      final target = decoded.width > 480 ? img.copyResize(decoded, width: 480) : decoded;
      final line1 = "DCC Apps - HUB PSG";
      final line2 = timeText;
      final line3 = locationText.length > 48 ? "${locationText.substring(0, 45)}..." : locationText;

      final font = img.arial14;
      const int charW = 8;
      const int lineH = 18;
      const int pad = 10;

      final int maxChars = <int>[line1.length, line2.length, line3.length].reduce((a, b) => a > b ? a : b);
      final int boxW = (maxChars * charW) + (pad * 2);
      const int boxH = (lineH * 3) + (pad * 2);

      final int startX = (target.width - boxW - 12).clamp(0, target.width - 1);
      final int startY = (target.height - boxH - 12).clamp(0, target.height - 1);

      img.fillRect(
        target,
        x1: startX,
        y1: startY,
        x2: target.width - 12,
        y2: target.height - 12,
        color: img.ColorRgba8(0, 0, 0, 165),
      );

      final white = img.ColorRgba8(255, 255, 255, 255);
      img.drawString(target, line1, font: font, x: startX + pad, y: startY + pad, color: white);
      img.drawString(target, line2, font: font, x: startX + pad, y: startY + pad + lineH, color: white);
      img.drawString(target, line3, font: font, x: startX + pad, y: startY + pad + (lineH * 2), color: white);

      finalBytes = Uint8List.fromList(img.encodeJpg(target, quality: 50));
    }

    final b64 = base64Encode(finalBytes);
    setState(() {
      if (isUnmatch) {
        unmatchPhoto = b64;
      } else {
        gapPhoto = b64;
      }
    });
  }

  Future _submit() async {
    if (scannedSloc.isEmpty || scannedSku.isEmpty || _goodCtrl.text.trim().isEmpty) {
      _msg("Harap Scan SLOC, Scan SKU, dan isi kotak Good!");
      return;
    }
    if (slocAccuracy == "Unmatch" && (_reasonUnmatchCtrl.text.trim().isEmpty || unmatchPhoto == null)) {
      _msg("SLOC Unmatch wajib mengambil foto kamera dan mengisi alasan!");
      return;
    }
    if ((gap != 0 || badQty != 0) && (_reasonGapCtrl.text.trim().isEmpty || gapPhoto == null)) {
      _msg("Terdapat Gap / Bad wajib mengambil foto kamera dan mengisi alasan!");
      return;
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
      "slocAccuracy": slocAccuracy,
      "gap": gap,
      "reasonUnmatch": _reasonUnmatchCtrl.text.trim(),
      "unmatchPhotoBase64": unmatchPhoto ?? "",
      "reasonGap": _reasonGapCtrl.text.trim(),
      "gapPhotoBase64": gapPhoto ?? "",
    });
    setState(() => isSubmitting = false);
    if (!mounted) return;
    if (res["status"] == "success") {
      Navigator.pop(context, true);
    } else {
      _msg(res["message"] ?? "Gagal submit data");
    }
  }

  void _msg(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), backgroundColor: Colors.red));

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final bool showUnmatchBox = slocAccuracy == "Unmatch";
    final bool showGapBox = gap != 0 || badQty != 0;
    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            TaskProgressHeader(
              title: widget.taskType,
              completed: widget.completedCount,
              total: widget.totalCount,
              showCloseRedX: true,
              onMenuTap: () {},
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _scanInputBox(_slocCtrl, "Scan SLOC", () => _openScanner(true)),
                    const SizedBox(height: 10),
                    _scanInputBox(_skuCtrl, "Scan SKU", () => _openScanner(false)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text("SLOC Accuracy : ", style: TextStyle(color: Colors.white, fontSize: 15)),
                        Text(
                          slocAccuracy,
                          style: TextStyle(
                            color: slocAccuracy == "Match" ? const Color(0xFF00E676) : const Color(0xFFFF1744),
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Detail Product", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          _detailRow("Product Name", ": ${item['productName']}"),
                          Row(
                            children: [
                              Expanded(child: _detailRow("SKU Number", ": ${item['skuNumber']}")),
                              const Text("Line", style: TextStyle(fontSize: 11.5)),
                            ],
                          ),
                          Row(
                            children: [
                              Expanded(child: _detailRow("Rack Name", ": ${item['rackName']}")),
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: Text("${item['line']}", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _statBox("Available", "$sysAvail", const Color(0xFFB9F6CA), const Color(0xFF00C853)),
                              const SizedBox(width: 8),
                              _statBox("Bad", "$sysBad", const Color(0xFFB2EBF2), const Color(0xFF00ACC1)),
                              const SizedBox(width: 8),
                              _statBox("LDP", "$ldp", const Color(0xFFFFE082), const Color(0xFFFF8F00)),
                              const SizedBox(width: 8),
                              _statBox("LBH", "$lbh", const Color(0xFFFF8A80), const Color(0xFFD50000)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _qtyInputBox("Good", _goodCtrl, const Color(0xFF69A896), true)),
                        const SizedBox(width: 12),
                        Expanded(child: _qtyInputBox("Bad", _badCtrl, const Color(0xFF8E748A), true)),
                        const SizedBox(width: 12),
                        Expanded(child: _qtyReadOnlyBox("Gap", "$gap", const Color(0xFF93A1B8))),
                      ],
                    ),
                    if (showUnmatchBox) ...[
                      const SizedBox(height: 12),
                      _evidenceSection("Reason SLOC Unmatch...", _reasonUnmatchCtrl, unmatchPhoto != null, () => _takePhoto(true)),
                    ],
                    if (showGapBox) ...[
                      const SizedBox(height: 12),
                      _evidenceSection("Reason Gap / Bad ...", _reasonGapCtrl, gapPhoto != null, () => _takePhoto(false)),
                    ],
                    const SizedBox(height: 22),
                    Center(
                      child: GestureDetector(
                        onTap: isSubmitting ? null : _submit,
                        child: Container(
                          width: 170,
                          height: 46,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFF00B0FF), Color(0xFF0288D1)]),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: const Color(0xFF00B0FF).withOpacity(0.5), blurRadius: 10)],
                          ),
                          child: isSubmitting
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text("Submit", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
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

  Widget _scanInputBox(TextEditingController ctrl, String hint, VoidCallback onScanTap) {
    return Container(
      height: 46,
      padding: const EdgeInsets.only(left: 14, right: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.35),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: ctrl,
              style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: Colors.white, fontSize: 17, fontStyle: FontStyle.italic, fontWeight: FontWeight.normal),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 30),
            onPressed: onScanTap,
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 90, child: Text(label, style: const TextStyle(fontSize: 11.5))),
          Expanded(child: Text(val, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _statBox(String label, String val, Color bg, Color borderAndText) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderAndText, width: 2)),
        child: Column(
          children: [
            Text(label, style: TextStyle(color: borderAndText, fontSize: 10.5, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(val, style: TextStyle(color: borderAndText, fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _qtyInputBox(String title, TextEditingController ctrl, Color bg, bool editable) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 15)),
        const SizedBox(height: 4),
        Container(
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 2.5)),
          child: TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
            onChanged: (_) => setState(() {}),
          ),
        ),
      ],
    );
  }

  Widget _qtyReadOnlyBox(String title, String val, Color bg) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 15)),
        const SizedBox(height: 4),
        Container(
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 2.5)),
          child: Text(val, style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _evidenceSection(String hint, TextEditingController ctrl, bool hasPhoto, VoidCallback onCamera) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: const Color(0xFF0D6EBD).withOpacity(0.85), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          GestureDetector(
            onTap: onCamera,
            child: Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: hasPhoto ? const Color(0xFFB9F6CA) : const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.black54, width: 1.5),
              ),
              child: Icon(hasPhoto ? Icons.check_circle : Icons.camera_alt_outlined, size: 38, color: hasPhoto ? Colors.green : Colors.black87),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 78,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(color: const Color(0xFFECEFF1), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.black54)),
              child: TextField(
                controller: ctrl,
                maxLines: 3,
                maxLength: 100,
                style: const TextStyle(fontSize: 12),
                decoration: InputDecoration(hintText: hint, border: InputBorder.none, counterText: ""),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 3. LAYAR SCANNER KAMERA DENGAN ZOOM VISUAL + TORCH (APK) / SCREEN BOOST (WEB)
class CustomBarcodeScannerScreen extends StatefulWidget {
  final String title;
  const CustomBarcodeScannerScreen({super.key, required this.title});
  @override
  State<CustomBarcodeScannerScreen> createState() => _CustomBarcodeScannerScreenState();
}

class _CustomBarcodeScannerScreenState extends State<CustomBarcodeScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    facing: CameraFacing.back,
    detectionSpeed: DetectionSpeed.normal,
    cameraResolution: const Size(1280, 720),
  );

  String statusText = "Arahkan kamera ke barcode";
  Color statusColor = Colors.amber;
  bool done = false;
  bool torchOn = false;
  bool screenBoostOn = false;
  bool isZoomed = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _toggleFlash() async {
    if (kIsWeb) {
      setState(() => screenBoostOn = !screenBoostOn);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            screenBoostOn
                ? "LED Web diblokir browser: Screen Boost aktif."
                : "Screen Boost dimatikan.",
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    try {
      await _controller.toggleTorch();
      setState(() => torchOn = !torchOn);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Flash tidak didukung pada perangkat ini."),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _toggleZoom() async {
    final nextZoom = !isZoomed;
    setState(() => isZoomed = nextZoom);
    if (!kIsWeb) {
      try {
        await _controller.setZoomScale(nextZoom ? 0.5 : 0.0);
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isFlashActive = kIsWeb ? screenBoostOn : torchOn;

    return Scaffold(
      body: Stack(
        children: [
          // Transform.scale memberikan efek Zoom 2x di Web/iPhone
          ClipRect(
            child: Transform.scale(
              scale: (kIsWeb && isZoomed) ? 2.0 : 1.0,
              child: MobileScanner(
                controller: _controller,
                onDetect: (cap) async {
                  if (done) return;
                  final barcodes = cap.barcodes;
                  if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                    done = true;
                    final code = barcodes.first.rawValue!;
                    setState(() {
                      statusText = "Success";
                      statusColor = const Color(0xFF00E676);
                    });
                    await Future.delayed(const Duration(milliseconds: 300));
                    if (!context.mounted) return;
                    Navigator.pop(context, code);
                  }
                },
              ),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.35)),
          if (kIsWeb && screenBoostOn)
            IgnorePointer(
              child: Container(color: Colors.white.withOpacity(0.75)),
            ),
          Center(
            child: Container(
              width: 250,
              height: 180,
              decoration: BoxDecoration(
                border: Border.all(
                  color: (kIsWeb && screenBoostOn) ? Colors.black87 : Colors.white54,
                  width: 1.5,
                ),
                color: Colors.white.withOpacity(0.1),
              ),
              child: Stack(
                children: [
                  Center(child: Container(height: 1.5, width: 200, color: const Color(0xFF00E676))),
                  Center(child: Container(width: 1.5, height: 140, color: const Color(0xFF00E676))),
                ],
              ),
            ),
          ),
          Positioned(
            top: 110,
            left: 0,
            right: 0,
            child: Text(
              widget.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: (kIsWeb && screenBoostOn) ? Colors.black87 : Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Positioned(
            bottom: 130,
            left: 0,
            right: 0,
            child: Text(
              statusText,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: (kIsWeb && screenBoostOn) ? const Color(0xFF007E33) : statusColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 12,
            right: 12,
            child: SafeArea(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      color: (kIsWeb && screenBoostOn) ? Colors.black87 : Colors.white,
                      size: 32,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Row(
                    children: [
                      TextButton(
                        onPressed: _toggleZoom,
                        style: TextButton.styleFrom(
                          backgroundColor: isZoomed ? const Color(0xFF0288D1) : Colors.black54,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(isZoomed ? "Zoom 2x" : "Zoom 1x"),
                      ),
                      const SizedBox(width: 8),
                      Tooltip(
                        message: kIsWeb ? "Screen Boost (Web)" : "Flash / Torch",
                        child: IconButton(
                          style: IconButton.styleFrom(
                            backgroundColor: isFlashActive ? const Color(0xFFFFD600) : Colors.black54,
                          ),
                          icon: Icon(
                            kIsWeb
                                ? (screenBoostOn ? Icons.wb_sunny : Icons.wb_sunny_outlined)
                                : (torchOn ? Icons.flash_on : Icons.flash_off),
                            color: isFlashActive ? Colors.black : Colors.white,
                            size: 28,
                          ),
                          onPressed: _toggleFlash,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 4. HALAMAN PRINT REPORT SESUAI MOCKUP + DOWNLOAD PDF
class PrintReportScreen extends StatefulWidget {
  const PrintReportScreen({super.key});
  @override
  State<PrintReportScreen> createState() => _PrintReportScreenState();
}

class _PrintReportScreenState extends State<PrintReportScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final PdfViewerController _pdfCtrl = PdfViewerController();
  String? selectedReport;
  Uint8List? pdfBytes;
  bool isLoading = false;
  int currentPage = 1;
  int totalPages = 1;
  double zoomLevel = 1.0;
  String staffId = "", name = "", department = "", photoUrl = "";

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      staffId = prefs.getString("staffId") ?? "";
      name = prefs.getString("name") ?? "";
      department = prefs.getString("department") ?? "";
      photoUrl = prefs.getString("photoUrl") ?? "";
    });
  }

  Future<void> _loadPdf(String reportType) async {
    setState(() {
      selectedReport = reportType;
      isLoading = true;
      pdfBytes = null;
    });
    final res = await ApiService.postRequest({"action": "getReportPdf", "reportType": reportType, "staffId": staffId});
    if (mounted) {
      setState(() {
        isLoading = false;
        if (res["status"] == "success" && res["pdfBase64"] != null) {
          pdfBytes = base64Decode(res["pdfBase64"]);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res["message"] ?? "Gagal memuat PDF")));
        }
      });
    }
  }

  Future<void> _downloadOrSharePdf() async {
    if (pdfBytes == null) return;
    try {
      final cleanName = (selectedReport ?? "Report_DCC").replaceAll(" ", "_");
      final fileName = "${cleanName}_$staffId.pdf";
      await downloadOrSharePdf(pdfBytes!, fileName, selectedReport ?? "Report_DCC");
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal mengunduh PDF: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool active = pdfBytes != null;

    return Scaffold(
      key: _scaffoldKey,
      drawer: CustomGlassSidebar(name: name, department: department, staffId: staffId, photoUrl: photoUrl, onRefreshParent: _loadUser),
      body: AppBackground(
        child: Column(
          children: [
            WelcomeHeader(name: name, onMenuTap: () => _scaffoldKey.currentState?.openDrawer()),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
                child: GlassCard(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Expanded(child: Text("Select Type DCC Report", style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold))),
                                Expanded(
                                  child: Container(
                                    height: 32,
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    decoration: BoxDecoration(color: const Color(0xFFECEFF1), borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.grey.shade400)),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: selectedReport,
                                        isExpanded: true,
                                        hint: const Text("", style: TextStyle(fontSize: 12)),
                                        items: ["DCC List Gang TA", "DCC IC", "DCC QA", "DCC Rokok", "DCC Khusus"]
                                            .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 11.5))))
                                            .toList(),
                                        onChanged: (v) {
                                          if (v != null) _loadPdf(v);
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.description_outlined, color: Colors.blue, size: 18),
                                    SizedBox(width: 6),
                                    Text("Dokumen", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                Row(
                                  children: [
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF1DB954),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        minimumSize: const Size(0, 28),
                                      ),
                                      icon: const Icon(Icons.download, size: 15),
                                      label: const Text("Download", style: TextStyle(fontSize: 11)),
                                      onPressed: active ? _downloadOrSharePdf : null,
                                    ),
                                    const SizedBox(width: 6),
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), minimumSize: const Size(0, 28)),
                                      icon: const Icon(Icons.fullscreen, size: 15),
                                      label: const Text("Detail", style: TextStyle(fontSize: 11)),
                                      onPressed: active
                                          ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(appBar: AppBar(title: Text(selectedReport ?? "Detail PDF")), body: SfPdfViewer.memory(pdfBytes!))))
                                          : null,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text("Hal.  $currentPage / $totalPages", style: const TextStyle(fontSize: 12)),
                                const SizedBox(width: 12),
                                IconButton(
                                  icon: const Icon(Icons.remove, size: 18),
                                  onPressed: active ? () => setState(() { zoomLevel = (zoomLevel - 0.25).clamp(0.5, 3.0); _pdfCtrl.zoomLevel = zoomLevel; }) : null,
                                ),
                                Text("${(zoomLevel * 100).round()}%", style: const TextStyle(fontSize: 12)),
                                IconButton(
                                  icon: const Icon(Icons.add, size: 18),
                                  onPressed: active ? () => setState(() { zoomLevel = (zoomLevel + 0.25).clamp(0.5, 3.0); _pdfCtrl.zoomLevel = zoomLevel; }) : null,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.fit_screen, color: Colors.blue, size: 20),
                                  onPressed: active ? () => setState(() { zoomLevel = 1.0; _pdfCtrl.zoomLevel = 1.0; }) : null,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Container(
                          color: Colors.grey.shade300,
                          child: isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : pdfBytes != null
                                  ? SfPdfViewer.memory(
                                      pdfBytes!,
                                      controller: _pdfCtrl,
                                      onDocumentLoaded: (d) => setState(() => totalPages = d.document.pages.count),
                                      onPageChanged: (p) => setState(() => currentPage = p.newPageNumber),
                                    )
                                  : const Center(child: Text("Pilih Type DCC Report di atas untuk memuat dokumen", style: TextStyle(fontSize: 12, color: Colors.black54))),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
