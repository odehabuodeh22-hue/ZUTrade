import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/item_model.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../services/file_service.dart';
import '../services/metadata_service.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  List<Map<String, dynamic>> _faculties = [];
  List<Map<String, dynamic>> _majors = [];
  List<Map<String, dynamic>> _categories = [];
  String? _selectedFacultyId;
  String? _selectedMajorId;
  String? _selectedCategoryId;
  bool _isFree = true;
  bool _isDigital = false;
  File? _selectedFile;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMetadata();
  }

  Future<void> _loadMetadata() async {
    final metaService = MetadataService();
    final facs = await metaService.getFaculties();
    final cats = await metaService.getCategories();
    if (mounted) {
      setState(() {
        _faculties = facs;
        _categories = cats;
      });
    }
  }

  void _onFacultyChanged(String? facultyId) {
    setState(() {
      _selectedFacultyId = facultyId;
      _selectedMajorId = null;
      final selectedFac = _faculties.firstWhere(
        (f) => f['id'] == facultyId,
        orElse: () => {},
      );
      _majors = List<Map<String, dynamic>>.from(selectedFac['majors'] ?? []);
    });
  }

  Future<void> _pickFile() async {
    File? file;
    if (_isDigital) {
      file = await FileService().pickPDF();
    } else {
      file = await FileService().pickImage();
    }
    if (file != null) {
      setState(() => _selectedFile = file);
    }
  }

  Future<void> _submitPost() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isDigital ? "Please upload a PDF file" : "Please upload an image",
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final user = Provider.of<AuthService>(context, listen: false).currentUser;
    final db = Provider.of<DatabaseService>(context, listen: false);

    try {
      String uploadedUrl = await FileService().uploadFile(
        _selectedFile!,
        isPdf: _isDigital,
      );

      final catData = _categories.firstWhere(
        (c) => c['id'] == _selectedCategoryId,
      );
      final facData = _faculties.firstWhere(
        (f) => f['id'] == _selectedFacultyId,
      );
      final majData = _majors.firstWhere((m) => m['id'] == _selectedMajorId);

      // --- (MODIFIED: Fetch user's full info including profile image) ---
      final userDoc = await db.getUser(user!.uid);
      final String sellerName = userDoc?.fullName ?? user.email!.split('@')[0];
      final String sellerAvatar = userDoc?.profileImage ?? ''; // Get avatar URL

      final newItem = ItemModel(
        itemId: '',
        title: _titleController.text,
        description: _descController.text,
        price: _isFree ? 0.0 : double.parse(_priceController.text),
        isDigital: _isDigital,
        images: !_isDigital ? [uploadedUrl] : [],
        digitalFileUrl: _isDigital ? uploadedUrl : null,
        category: {'id': catData['id'], 'name': catData['name']},
        faculty: {'id': facData['id'], 'name': facData['name']},
        major: {'id': majData['id'], 'name': majData['name']},
        seller: {
          'id': user.uid,
          'name': sellerName,
          'avatar': sellerAvatar, // Save avatar URL with the item
        },
        stats: {'views': 0, 'favorites': 0},
        createdAt: DateTime.now(),
        status: 'available',
      );

      await db.uploadItem(newItem);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Item Posted Successfully!")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ... (UI part remains the same, no changes needed here)
    return Scaffold(
      appBar: AppBar(title: const Text("Upload Item")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: "Item Title",
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedCategoryId,
                      items: _categories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c['id'] as String,
                              child: Text(c['name']),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _selectedCategoryId = v),
                      decoration: const InputDecoration(
                        labelText: "Category",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      value: _selectedFacultyId,
                      items: _faculties
                          .map(
                            (f) => DropdownMenuItem(
                              value: f['id'] as String,
                              child: Text(f['name']),
                            ),
                          )
                          .toList(),
                      onChanged: _onFacultyChanged,
                      decoration: const InputDecoration(
                        labelText: "Faculty",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_selectedFacultyId != null)
                      DropdownButtonFormField<String>(
                        value: _selectedMajorId,
                        items: _majors
                            .map(
                              (m) => DropdownMenuItem(
                                value: m['id'] as String,
                                child: Text(m['name']),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _selectedMajorId = v),
                        decoration: const InputDecoration(
                          labelText: "Major",
                          border: OutlineInputBorder(),
                        ),
                      ),
                    const Divider(height: 30),
                    SwitchListTile(
                      title: const Text("Digital Item (PDF)?"),
                      subtitle: const Text("Lecture notes, summaries..."),
                      value: _isDigital,
                      onChanged: (v) {
                        setState(() {
                          _isDigital = v;
                          _selectedFile = null;
                        });
                      },
                    ),
                    GestureDetector(
                      onTap: _pickFile,
                      child: Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade400),
                        ),
                        child: _selectedFile == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _isDigital
                                        ? Icons.picture_as_pdf
                                        : Icons.camera_alt,
                                    size: 40,
                                    color: Colors.grey,
                                  ),
                                  Text(
                                    _isDigital
                                        ? "Tap to upload PDF"
                                        : "Tap to upload Image",
                                  ),
                                ],
                              )
                            : _isDigital
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                    size: 40,
                                  ),
                                  Text(
                                    "PDF Selected",
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  _selectedFile!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    CheckboxListTile(
                      title: const Text("Available for Free / Exchange"),
                      value: _isFree,
                      onChanged: (v) => setState(() => _isFree = v!),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    if (!_isFree)
                      TextFormField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Price (JOD)",
                          border: OutlineInputBorder(),
                        ),
                      ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: "Description",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _submitPost,
                        child: const Text("Upload Item"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
