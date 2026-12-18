import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'performance_tracker.dart'; // <--- استدعاء المتتبع

class FileService {
  final ImagePicker _picker = ImagePicker();
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<File?> pickImage() async {
    return FirebasePerformanceTracker.track(
      traceName: "file_pick_image",
      functionToTrack: () async {
        final XFile? image = await _picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 70,
        );
        if (image != null) return File(image.path);
        return null;
      },
    );
  }

  Future<File?> pickPDF() async {
    return FirebasePerformanceTracker.track(
      traceName: "file_pick_pdf",
      functionToTrack: () async {
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf'],
        );
        if (result != null && result.files.single.path != null) {
          return File(result.files.single.path!);
        }
        return null;
      },
    );
  }

  Future<String> uploadFile(
    File file, {
    String folderPath = 'uploads',
    bool isPdf = false,
  }) async {
    return FirebasePerformanceTracker.track(
      traceName: "file_upload",
      attributes: {'is_pdf': isPdf.toString(), 'folder': folderPath},
      functionToTrack: () async {
        // The original try-catch is no longer needed here as the tracker handles it
        String fileName = DateTime.now().millisecondsSinceEpoch.toString();
        String extension = isPdf ? 'pdf' : 'jpg';
        Reference ref = _storage.ref().child('$folderPath/$fileName.$extension');
        UploadTask uploadTask = ref.putFile(file);
        TaskSnapshot snapshot = await uploadTask;
        String downloadUrl = await snapshot.ref.getDownloadURL();
        return downloadUrl;
      },
    );
  }
}
