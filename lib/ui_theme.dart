import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';
import 'task_pages.dart';

class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF072B61),
        image: DecorationImage(image: AssetImage('bg.png'), fit: BoxFit.cover),
      ),
      child: SafeArea(child: child),
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  const GlassCard({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.78),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: child,
    );
  }
}

class WelcomeHeader extends StatelessWidget {
  final String name;
  final VoidCallback onMenuTap;
  const WelcomeHeader({super.key, required this.name, required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF062467).withOpacity(0.70),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onMenuTap,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (_) => Container(
                width: 38,
                height: 6,
                margin: const EdgeInsets.symmetric(vertical: 2.5),
                decoration: BoxDecoration(color: const Color(0xFF19B5FE), borderRadius: BorderRadius.circular(4)),
              )),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Welcome,", style: TextStyle(color: Color(0xFF29B6F6), fontSize: 15, fontWeight: FontWeight.w500)),
                Text(name.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TaskProgressHeader extends StatelessWidget {
  final String title;
  final int completed;
  final int total;
  final bool showCloseRedX;
  final VoidCallback onMenuTap;

  const TaskProgressHeader({super.key, required this.title, required this.completed, required this.total, this.showCloseRedX = false, required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    final double ratio = total > 0 ? (completed / total).clamp(0.0, 1.0) : 0.0;
    final int percent = (ratio * 100).round();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF062467).withOpacity(0.70),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: showCloseRedX ? null : onMenuTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (_) => Container(
                    width: 38,
                    height: 6,
                    margin: const EdgeInsets.symmetric(vertical: 2.5),
                    decoration: BoxDecoration(color: const Color(0xFF19B5FE), borderRadius: BorderRadius.circular(4)),
                  )),
                ),
                if (showCloseRedX)
                  const Positioned(right: -6, bottom: -4, child: Icon(Icons.close, color: Colors.red, size: 22)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF19B5FE), fontSize: 20, fontWeight: FontWeight.bold))),
                    Text("$percent %", style: const TextStyle(color: Color(0xFF00E676), fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 5),
                Container(
                  height: 8,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0277BD).withOpacity(0.75),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: ratio,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF00E676),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Align(alignment: Alignment.centerRight, child: Text("$completed / $total", style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CustomGlassSidebar extends StatelessWidget {
  final String name;
  final String department;
  final String staffId;
  final String photoUrl;
  final VoidCallback onRefreshParent;

  const CustomGlassSidebar({super.key, required this.name, required this.department, required this.staffId, required this.photoUrl, required this.onRefreshParent});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.56,
      backgroundColor: const Color(0xFF0F5288).withOpacity(0.9),
      child: SafeArea(
        child: Column(
          children: [
            Align(alignment: Alignment.topRight, child: IconButton(icon: const Icon(Icons.close, color: Colors.white, size: 28), onPressed: () => Navigator.pop(context))),
            CircleAvatar(
              radius: 44,
              backgroundColor: Colors.white,
              backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
              child: photoUrl.isEmpty ? const Icon(Icons.person, size: 54, color: Colors.grey) : null,
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(name.toUpperCase(), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
            ),
            Text(department, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            Text(staffId, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 18),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: [
                  _navItem("Dashboard", () {
                    Navigator.pop(context);
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
                  }),
                  _navItem("DCC List Gang TA", () => _openTask(context, "DCC List Gang TA")),
                  if (department == "Inventory Control") _navItem("DCC IC", () => _openTask(context, "DCC IC")),
                  if (department == "Quality Assurance") _navItem("DCC QA", () => _openTask(context, "DCC QA")),
                  _navItem("DCC Rokok", () => _openTask(context, "DCC Rokok")),
                  _navItem("DCC Khusus", () => _openTask(context, "DCC Khusus")),
                  _navItem("Print Report", () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const PrintReportScreen()));
                  }),
                  _navItem("Setting", () async {
                    Navigator.pop(context);
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingScreen()));
                    onRefreshParent();
                  }),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: TextButton(
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.clear();
                  if (!context.mounted) return;
Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
},
child: const Text("Log Out", style: TextStyle(color: Colors.white, fontSize: 18)),
),
),
],
),
),
);
}
Widget _navItem(String label, VoidCallback onTap) {
return InkWell(
onTap: onTap,
child: Padding(
padding: const EdgeInsets.symmetric(vertical: 9),
child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
),
);
}
Future<void> _openTask(BuildContext context, String type) async {
  Navigator.pop(context);
  await Navigator.push(context, MaterialPageRoute(builder: (_) => TaskListScreen(taskType: type)));
  onRefreshParent();
  }
}
