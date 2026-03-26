import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'database/database.dart';

class AllPage extends StatefulWidget {
  final String category;

  const AllPage({super.key, required this.category});

  @override
  State<AllPage> createState() => _AllPageState();
}

class _AllPageState extends State<AllPage> {
  List<Map<String, dynamic>> passwords = [];
  List<bool> _isObscured = [];
  String _sortBy = 'newest';

  @override
  void initState() {
    super.initState();
    _loadPasswords();
  }

  List<Map<String, dynamic>> get _sortedPasswords {
    final list = List<Map<String, dynamic>>.from(passwords);
    switch (_sortBy) {
      case 'a-z':
        list.sort((a, b) => a['site'].toString().toLowerCase()
            .compareTo(b['site'].toString().toLowerCase()));
      case 'z-a':
        list.sort((a, b) => b['site'].toString().toLowerCase()
            .compareTo(a['site'].toString().toLowerCase()));
      case 'oldest':
        list.sort((a, b) => a['id'].compareTo(b['id']));
      case 'newest':
      default:
        list.sort((a, b) => b['id'].compareTo(a['id']));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final sorted = _sortedPasswords;

    return Scaffold(
      backgroundColor: const Color(0xFFE5E2D9),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(25.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.category == "All"
                            ? "My Vault"
                            : "${widget.category}",
                        style: const TextStyle(
                            fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                      Text("${sorted.length} items secured",
                          style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: PopupMenuButton<String>(
                          icon: const Icon(Icons.sort_rounded),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15)),
                          color: const Color(0xFFE5E2D9),
                          onSelected: (val) => setState(() => _sortBy = val),
                          itemBuilder: (context) => [
                            _buildSortItem('newest', 'Newest First', Icons.arrow_downward),
                            _buildSortItem('oldest', 'Oldest First', Icons.arrow_upward),
                            _buildSortItem('a-z', 'A → Z', Icons.sort_by_alpha),
                            _buildSortItem('z-a', 'Z → A', Icons.sort_by_alpha),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: sorted.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(30),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.shield_outlined,
                                size: 60, color: Colors.black26),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            "No passwords yet",
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black45),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.category == "All"
                                ? "Tap + on the home screen to add your first password"
                                : "No ${widget.category} passwords saved yet",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.black38, fontSize: 13),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: sorted.length,
                      itemBuilder: (context, index) {
                        return _buildPasswordCard(sorted[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordCard(Map<String, dynamic> item) {
    final originalIndex = passwords.indexWhere((p) => p['id'] == item['id']);

    // parse custom fields
    List<Map<String, dynamic>> extraFields = [];
    try {
      final raw = item['extra'];
      if (raw != null && raw != '[]' && raw.toString().isNotEmpty) {
        extraFields = List<Map<String, dynamic>>.from(jsonDecode(raw));
      }
    } catch (_) {}

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(25),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(25),
        onTap: () => _copyToClipboard(item["pass"]!, item["site"]!),
        onLongPress: () { 
          _editPassword(item);
        },
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.shield_outlined, color: Colors.black87),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item["site"]!,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(item["user"]!,
                        style: const TextStyle(
                            color: Colors.black54, fontSize: 13)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          _isObscured[originalIndex]
                              ? "••••••••"
                              : item["pass"]!,
                          style: TextStyle(
                            color: _isObscured[originalIndex]
                                ? Colors.black26
                                : Colors.blueGrey,
                            fontWeight: FontWeight.bold,
                            letterSpacing:
                                _isObscured[originalIndex] ? 2 : 0,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.copy_rounded,
                            size: 14, color: Colors.black26),
                      ],
                    ),
                    // Custom fields display
                    if (extraFields.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Divider(height: 1, color: Colors.black12),
                      const SizedBox(height: 8),
                      ...extraFields.map((f) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("${f['label']}: ",
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black45,
                                        fontWeight: FontWeight.w600)),
                                Expanded(
                                  child: Text(f['value'],
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black54)),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    icon: Icon(
                        _isObscured[originalIndex]
                            ? Icons.visibility_off
                            : Icons.visibility,
                        size: 20),
                    onPressed: () => setState(() =>
                        _isObscured[originalIndex] =
                            !_isObscured[originalIndex]),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        size: 20, color: Colors.redAccent),
                    onPressed: () => _confirmDelete(item),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildSortItem(
      String value, String label, IconData icon) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon,
              size: 18,
              color: _sortBy == value ? Colors.black : Colors.black45),
          const SizedBox(width: 10),
          Text(label,
              style: TextStyle(
                  fontWeight: _sortBy == value
                      ? FontWeight.bold
                      : FontWeight.normal)),
        ],
      ),
    );
  }

    void _copyToClipboard(String text, String site) {
      Clipboard.setData(ClipboardData(text: text)).then((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Password for $site copied!"),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.black87,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      });
    }

  Widget _buildDialogField(
      TextEditingController controller, String label, IconData icon,
      {bool obscure = false}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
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

  void _confirmDelete(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFE5E2D9),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Delete Vault?"),
        content: Text(
            "Are you sure you want to remove the password for ${item['site']}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel",
                style: TextStyle(color: Colors.black54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              await DatabaseHelper.instance.delete(item['id']);
              await _loadPasswords();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Password deleted")),
              );
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  Future<void> _loadPasswords() async {
    final data = widget.category == "All"
        ? await DatabaseHelper.instance.getAll()
        : await DatabaseHelper.instance.getByCategory(widget.category);

    setState(() {
      passwords = data;
      _isObscured = List.generate(passwords.length, (index) => true);
    });
  }

  void _editPassword(Map<String, dynamic> item) {
    final siteController = TextEditingController(text: item['site']);
    final userController = TextEditingController(text: item['user']);
    final passController = TextEditingController(text: item['pass']);

    final categoryOptions = ['Social', 'Banking', 'Fun', 'Wi-Fi', 'Email'];
    String selectedCategory = item['category'] ?? categoryOptions.first;

    // load existing custom fields
    List<Map<String, TextEditingController>> customFields = [];
    try {
      final raw = item['extra'];
      if (raw != null && raw != '[]' && raw.toString().isNotEmpty) {
        final decoded = List<Map<String, dynamic>>.from(jsonDecode(raw));
        customFields = decoded
            .map((f) => {
                  'label': TextEditingController(text: f['label']),
                  'value': TextEditingController(text: f['value']),
                })
            .toList();
      }
    } catch (_) {}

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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Edit Vault",
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        // Add field button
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
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.redAccent),
                          onPressed: () {
                            Navigator.pop(context);
                            _confirmDelete(item);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                _buildDialogField(siteController, "Site Name", Icons.web),
                const SizedBox(height: 10),
                _buildDialogField(
                    userController, "Username", Icons.person_outline),
                const SizedBox(height: 10),
                _buildDialogField(
                    passController, "Password", Icons.lock_outline,
                    obscure: true),
                const SizedBox(height: 10),

                // Custom fields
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
                          onTap: () => setSheetState(
                              () => customFields.removeAt(i)),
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
                  children: categoryOptions.map((cat) {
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
                    // custom fields
                    final extra = customFields
                        .where((f) => f['label']!.text.trim().isNotEmpty)
                        .map((f) => {
                              'label': f['label']!.text.trim(),
                              'value': f['value']!.text.trim(),
                            })
                        .toList();
                    await DatabaseHelper.instance.update({
                      'id': item['id'],
                      'site': siteController.text.trim(),
                      'user': userController.text.trim(),
                      'pass': passController.text,
                      'category': selectedCategory,
                      'extra': jsonEncode(extra),
                    });
                    await _loadPasswords();
                    Navigator.pop(context);
                  },
                  child: const Text("Save Changes"),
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
    switch (category) {
      case 'Social': return Icons.people;
      case 'Banking': return Icons.account_balance;
      case 'Fun': return Icons.movie;
      case 'Wi-Fi': return Icons.wifi;
      case 'Email': return Icons.email;
      default: return Icons.folder;
    }
}


}