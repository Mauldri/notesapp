import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class DebugHelper {
  static Future<void> showDatabaseInfo(BuildContext context) async {
    try {
      final handler = DatabaseHelper();
      
      // Check if profiles table exists
      final tableExists = await handler.isProfilTableExists();
      
      // Get profile data
      final profile = await handler.getProfile();
      
      String info = '''
Database Info:
- Profiles table exists: $tableExists
- Profile data: ${profile != null ? 'Found' : 'Not found'}
${profile != null ? '- Name: ${profile.nama}' : ''}
${profile != null ? '- Hobi: ${profile.hobi}' : ''}
${profile != null ? '- Tanggal Lahir: ${profile.tanggalLahir}' : ''}
${profile != null ? '- Foto: ${profile.fotoProfil}' : ''}
      ''';
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Database Info'),
          content: Text(info),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
            if (profile != null)
              TextButton(
                onPressed: () async {
                  await handler.resetDatabase();
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Database reset successfully'),
                      backgroundColor: Colors.teal,
                    ),
                  );
                },
                child: const Text('Reset DB'),
              ),
          ],
        ),
      );
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Database Error'),
          content: Text('Error: $e'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }
}


