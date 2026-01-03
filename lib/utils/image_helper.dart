import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ImageHelper {
  static Future<String> saveImageToLocal(File imageFile) async {
    try {
      // Check if file exists
      if (!await imageFile.exists()) {
        throw Exception('Source image file does not exist');
      }
      
      // Get application documents directory
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String imagesDir = path.join(appDir.path, 'profile_images');
      
      // Create images directory if it doesn't exist
      final Directory imagesDirectory = Directory(imagesDir);
      if (!await imagesDirectory.exists()) {
        await imagesDirectory.create(recursive: true);
      }
      
      // Generate unique filename
      final String fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String filePath = path.join(imagesDir, fileName);
      
      // Copy image to local directory
      await imageFile.copy(filePath);
      
      return filePath;
    } catch (e) {
      throw Exception('Failed to save image: $e');
    }
  }
  
  static Future<void> deleteImage(String imagePath) async {
    try {
      if (imagePath != "assets/images/default_profile.png" && 
          imagePath.startsWith('/')) {
        final File file = File(imagePath);
        if (await file.exists()) {
          await file.delete();
        }
      }
    } catch (e) {
      print('Error deleting image: $e');
    }
  }
  
  static bool isLocalImage(String imagePath) {
    return imagePath != "assets/images/default_profile.png" && 
           imagePath.startsWith('/');
  }
}