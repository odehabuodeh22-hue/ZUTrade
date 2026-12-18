import 'package:flutter/material.dart';

import '../services/admin_service.dart';
import '../services/metadata_service.dart';
import '../models/item_model.dart';
import '../widgets/item_card.dart';

class SearchScreen extends StatefulWidget {
  final bool autofocus;
  const SearchScreen({super.key, this.autofocus = false});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();

  // متغيرات البحث والفلترة
  String _query = "";
  String? _selectedCategoryId;
  String? _selectedFacultyId;
  String? _selectedMajorId;

  // قوائم البيانات
  List<Map<String, dynamic>> _faculties = [];
  List<Map<String, dynamic>> _majors = [];

  // قائمة التصنيفات الثابتة
  final List<Map<String, dynamic>> _categories = [
    {'id': 'cat_books', 'name': 'Books'},
    {'id': 'cat_summaries', 'name': 'Summaries & Notes'},
    {'id': 'cat_past_exams', 'name': 'Past Exams'},
    {'id': 'cat_tools', 'name': 'Tools & Stationery'},
    {'id': 'cat_electronics', 'name': 'Electronics'},
    {'id': 'cat_other', 'name': 'Other'},
  ];

  @override
  void initState() {
    super.initState();
    _loadMetadata();
  }

  Future<void> _loadMetadata() async {
    final facs = await MetadataService().getFaculties();
    if (mounted) setState(() => _faculties = facs);
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              top: 24,
              left: 24,
              right: 24,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Filter Results",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedCategoryId = null;
                          _selectedFacultyId = null;
                          _selectedMajorId = null;
                          _majors = [];
                        });
                        Navigator.pop(ctx);
                      },
                      child: const Text(
                        "Clear All",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: _selectedCategoryId,
                  decoration: const InputDecoration(
                    labelText: "Category",
                    border: OutlineInputBorder(),
                  ),
                  items: _categories
                      .map(
                        (c) => DropdownMenuItem(
                          value: c['id'] as String,
                          child: Text(c['name']),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    setSheetState(() => _selectedCategoryId = v);
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: _selectedFacultyId,
                  decoration: const InputDecoration(
                    labelText: "Faculty",
                    border: OutlineInputBorder(),
                  ),
                  items: _faculties
                      .map(
                        (f) => DropdownMenuItem(
                          value: f['id'] as String,
                          child: Text(f['name']),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    setSheetState(() {
                      _selectedFacultyId = val;
                      _selectedMajorId = null;
                      if (val != null) {
                        final selectedFac = _faculties.firstWhere(
                          (f) => f['id'] == val,
                          orElse: () => {},
                        );
                        _majors = List<Map<String, dynamic>>.from(
                          selectedFac['majors'] ?? [],
                        );
                      } else {
                        _majors = [];
                      }
                    });
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  isExpanded: true, // <-- تم تطبيق الحل هنا أيضاً
                  value: _selectedMajorId,
                  decoration: const InputDecoration(
                    labelText: "Major",
                    border: OutlineInputBorder(),
                  ),
                  disabledHint: const Text("Select Faculty first"),
                  onChanged: _majors.isEmpty
                      ? null
                      : (v) {
                          setSheetState(() => _selectedMajorId = v);
                        },
                  items: _majors
                      .map(
                        (m) => DropdownMenuItem(
                          value: m['id'] as String,
                          child: Text(m['name']),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E88E5),
                    ),
                    onPressed: () {
                      setState(() {});
                      Navigator.pop(ctx);
                    },
                    child: const Text(
                      "Apply Filters",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminService = AdminService();
    final bool isSearchActive =
        _query.trim().isNotEmpty ||
        _selectedCategoryId != null ||
        _selectedFacultyId != null ||
        _selectedMajorId != null;

    return Scaffold(
      appBar: AppBar(title: const Text("Search")),
      body: Column(
        children: [
          // Search Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    autofocus: widget.autofocus,
                    decoration: const InputDecoration(
                      hintText: "Search items...",
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                    onChanged: (val) => setState(() => _query = val),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color:
                        (_selectedCategoryId != null ||
                            _selectedFacultyId != null)
                        ? Colors.blue.shade50
                        : null,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade400),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.filter_list,
                      color:
                          (_selectedCategoryId != null ||
                              _selectedFacultyId != null)
                          ? Colors.blue
                          : Colors.grey,
                    ),
                    onPressed: _showFilterSheet,
                  ),
                ),
              ],
            ),
          ),
          // Filter Chips
          if (_selectedCategoryId != null || _selectedFacultyId != null)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  if (_selectedCategoryId != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Chip(
                        label: Text(
                          _categories.firstWhere(
                            (c) => c['id'] == _selectedCategoryId,
                          )['name'],
                        ),
                        onDeleted: () =>
                            setState(() => _selectedCategoryId = null),
                        backgroundColor: Colors.blue.shade100,
                      ),
                    ),
                  if (_selectedFacultyId != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Chip(
                        label: Text(
                          _faculties.firstWhere(
                            (f) => f['id'] == _selectedFacultyId,
                            orElse: () => {'name': 'Faculty'},
                          )['name'],
                        ),
                        onDeleted: () => setState(() {
                          _selectedFacultyId = null;
                          _selectedMajorId = null;
                        }),
                        backgroundColor: Colors.orange.shade100,
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: !isSearchActive
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.search, size: 80, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          "Type to search or use filters",
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : StreamBuilder<List<ItemModel>>(
                    stream: adminService.searchItems(
                      query: _query,
                      categoryId: _selectedCategoryId,
                      facultyId: _selectedFacultyId,
                      majorId: _selectedMajorId,
                    ),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final results = snapshot.data ?? [];
                      if (results.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.search_off,
                                size: 60,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 10),
                              Text(
                                "No results found.",
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        );
                      }
                      return GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.75,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                            ),
                        itemCount: results.length,
                        itemBuilder: (context, index) =>
                            ItemCard(item: results[index]),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
