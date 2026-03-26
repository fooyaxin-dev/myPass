import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:convert';
import 'allpwd.dart';
import 'database/database.dart';
import 'auth_service.dart';
import 'login.dart';
import 'signup.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _searchQuery = '';
  List<Map<String, dynamic>> _searchResults = [];
  Map<String, int> _categoryCounts = {};

  final List<Map<String, dynamic>> categories = [
    {"title": "All", "icon": Icons.key, "color": Colors.blue},
    {"title": "Social", "icon": Icons.people, "color": Colors.green},
    {"title": "Banking", "icon": Icons.account_balance, "color": Colors.amber},
    {"title": "Fun", "icon": Icons.movie, "color": Colors.purple},
    {"title": "Wi-Fi", "icon": Icons.wifi, "color": Colors.lightBlue},
    {"title": "Email", "icon": Icons.email, "color": Colors.red},
  ];

  List<String> get _categoryOptions =>
      categories.map((c) => c['title'] as String).where((t) => t != 'All').toList();

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    final all = await DatabaseHelper.instance.getAll();
    final counts = <String, int>{'All': all.length};
    for (final item in all) {
      final cat = item['category'] as String? ?? 'Other';
      counts[cat] = (counts[cat] ?? 0) + 1;
    }
    setState(() => _categoryCounts = counts);
  }

  Future<void> _onSearchChanged(String val) async {
    if (val.isEmpty) {
      setState(() {
        _searchQuery = '';
        _searchResults = [];
      });
      return;
    }
    final all = await DatabaseHelper.instance.getAll();
    final results = all.where((p) {
      return p['site'].toString().toLowerCase().contains(val.toLowerCase()) ||
          p['user'].toString().toLowerCase().contains(val.toLowerCase());
    }).toList();
    setState(() {
      _searchQuery = val;
      _searchResults = results;
    });
  }

  void _logout() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Logout",
      barrierColor: Colors.black.withOpacity(0.4),
      transitionDuration: const Duration(milliseconds: 300),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      pageBuilder: (context, _, __) => Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 40),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: const Color(0xFFE5E2D9),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.logout_rounded,
                      size: 30, color: Colors.black87),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Locking Vault",
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Your passwords will be safely locked.\nYou'll need your master password to get back in.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 13, color: Colors.black45, height: 1.5),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.center,
                          child: const Text("Cancel",
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black54)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const LoginPage()),
                            (route) => false,
                          );
                        },
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A1A1A),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.center,
                          child: const Text("Lock & Exit",
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    _confirmDeleteAccount();
                  },
                  child: Text(
                    "Delete Account",
                    style: TextStyle(
                      color: Colors.redAccent.withOpacity(0.7),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFE5E2D9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Delete Everything?",
            style: TextStyle(
                fontWeight: FontWeight.bold, color: Colors.redAccent)),
        content: const Text(
            "This will permanently erase ALL your saved passwords and your account. This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Keep My Data",
                style: TextStyle(color: Colors.black54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              await DatabaseHelper.instance.clearAll();
              await AuthService.clearMasterPassword();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const SignUpPage()),
                (route) => false,
              );
            },
            child: const Text("Delete Permanently"),
          ),
        ],
      ),
    );
  }

  String _generatePassword() {
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#\$%^&*';
    final rand = Random.secure();
    return List.generate(16, (i) => chars[rand.nextInt(chars.length)]).join();
  }

  Map<String, dynamic> _checkStrength(String password) {
    if (password.isEmpty)
      return {'label': '', 'color': Colors.transparent, 'value': 0.0};
    int score = 0;
    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    if (password.contains(RegExp(r'[A-Z]'))) score++;
    if (password.contains(RegExp(r'[a-z]'))) score++;
    if (password.contains(RegExp(r'[0-9]'))) score++;
    if (password.contains(RegExp(r'[!@#\$%^&*]'))) score++;
    if (score <= 2)
      return {'label': 'Weak', 'color': Colors.redAccent, 'value': 0.33};
    if (score <= 4)
      return {'label': 'Medium', 'color': Colors.orange, 'value': 0.66};
    return {'label': 'Strong', 'color': Colors.green, 'value': 1.0};
  }

  void _addPassword() {
    final siteController = TextEditingController();
    final userController = TextEditingController();
    final passController = TextEditingController();
    String selectedCategory = _categoryOptions.first;
    String passwordInput = '';
    List<Map<String, TextEditingController>> customFields = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => SingleChildScrollView(
          child: Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              top: 20,
              left: 20,
              right: 20,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFFE5E2D9),
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                //Title + add field button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Add New Vault",
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    GestureDetector(
                      onTap: () => setSheetState(() {
                        customFields.add({
                          'label': TextEditingController(),
                          'value': TextEditingController(),
                        });
                      }),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black12,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add, size: 16, color: Colors.black54),
                            SizedBox(width: 4),
                            Text("Add field",
                                style: TextStyle(
                                    fontSize: 12, color: Colors.black54)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildDialogField(siteController, "Site Name", Icons.web),
                const SizedBox(height: 10),
                _buildDialogField(
                    userController, "Username", Icons.person_outline),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: passController,
                        onChanged: (val) =>
                            setSheetState(() => passwordInput = val),
                        decoration: InputDecoration(
                          prefixIcon:
                              const Icon(Icons.lock_outline, size: 20),
                          labelText: "Password",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => setSheetState(() {
                        final generated = _generatePassword();
                        passController.text = generated;
                        passwordInput = generated;
                      }),
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child:
                            const Text('🎲', style: TextStyle(fontSize: 20)),
                      ),
                    ),
                  ],
                ),
                if (passwordInput.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Builder(builder: (context) {
                    final strength = _checkStrength(passwordInput);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: strength['value'],
                            backgroundColor: Colors.black12,
                            color: strength['color'],
                            minHeight: 6,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          strength['label'],
                          style: TextStyle(
                            fontSize: 12,
                            color: strength['color'],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    );
                  }),
                ],
                const SizedBox(height: 10),

                //Custom fields
                ...customFields.asMap().entries.map((entry) {
                  final i = entry.key;
                  final field = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: field['label'],
                            decoration: InputDecoration(
                              hintText: "Field name",
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide.none),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 15, vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: field['value'],
                            decoration: InputDecoration(
                              hintText: "Value",
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide.none),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 15, vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () =>
                              setSheetState(() => customFields.removeAt(i)),
                          child: const Icon(Icons.remove_circle_outline,
                              color: Colors.redAccent),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 10),
                
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _categoryOptions.map((cat) {
                    final isSelected = selectedCategory == cat;
                    return GestureDetector(
                      onTap: () => setSheetState(() => selectedCategory = cat),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.black : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _iconForCategory(cat),
                              size: 15,
                              color: isSelected ? Colors.white : Colors.black54,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              cat,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () async {
                    if (siteController.text.trim().isEmpty) return;
                    // custom fields
                    final extra = customFields
                        .where((f) => f['label']!.text.trim().isNotEmpty)
                        .map((f) => {
                              'label': f['label']!.text.trim(),
                              'value': f['value']!.text.trim(),
                            })
                        .toList();
                    await DatabaseHelper.instance.insert({
                      "site": siteController.text.trim(),
                      "user": userController.text.trim(),
                      "pass": passController.text,
                      "category": selectedCategory,
                      "extra": jsonEncode(extra),
                    });
                    await _loadCounts();
                    Navigator.pop(context);
                  },
                  child: const Text("Save to Vault"),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconForCategory(String category) {
    final match = categories.firstWhere(
      (c) => c['title'] == category,
      orElse: () => {"icon": Icons.folder},
    );
    return match['icon'] as IconData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5E2D9),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Passwords",
                      style: TextStyle(
                          fontSize: 34, fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.logout_rounded,
                            color: Colors.black54),
                        onPressed: _logout,
                      ),
                      const SizedBox(width: 4),
                      CircleAvatar(
                        backgroundColor: Colors.black,
                        child: IconButton(
                          icon: const Icon(Icons.add, color: Colors.white),
                          onPressed: _addPassword,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text("${_categoryCounts['All'] ?? 0} items secured",
                  style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 20),
              TextField(
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: "Search passwords...",
                  prefixIcon:
                      const Icon(Icons.search, color: Colors.black45),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.7),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => setState(() {
                            _searchQuery = '';
                            _searchResults = [];
                          }),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 15),
              Expanded(
                child: _searchQuery.isEmpty
                    ? GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                          childAspectRatio: 1.6,
                        ),
                        itemCount: categories.length,
                        itemBuilder: (context, index) =>
                            _buildCategoryCard(categories[index]),
                      )
                    : _searchResults.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.search_off,
                                    size: 48, color: Colors.black26),
                                SizedBox(height: 10),
                                Text("No results found",
                                    style:
                                        TextStyle(color: Colors.black45)),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: _searchResults.length,
                            itemBuilder: (context, index) =>
                                _buildSearchResultCard(
                                    _searchResults[index]),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResultCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle),
            child: const Icon(Icons.shield_outlined),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['site'],
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                Text(item['user'],
                    style: const TextStyle(
                        color: Colors.black54, fontSize: 13)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(item['category'] ?? 'Other',
                      style: const TextStyle(fontSize: 11)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(Map<String, dynamic> data) {
    final count = _categoryCounts[data['title']] ?? 0;

    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => AllPage(category: data['title'])),
        );
        _loadCounts();
      },
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: data['color'], shape: BoxShape.circle),
                  child: Icon(data['icon'], color: Colors.white, size: 20),
                ),
                if (count > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text("$count",
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
            Text(data['title'],
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogField(
      TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      obscureText: label == "Password",
      decoration: InputDecoration(
        prefixIcon: Icon(icon, size: 20),
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none),
      ),
    );
  }
}