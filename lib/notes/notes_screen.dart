import 'package:flutter/material.dart';
import 'package:noteds_app_5sia3/database/database_helper.dart';
import 'package:noteds_app_5sia3/models/note_model.dart';
import 'package:intl/intl.dart';
import 'package:noteds_app_5sia3/provider/theme_provider.dart';
import 'package:provider/provider.dart';
import '../auth/login_screen.dart';
import 'create_note_screen.dart';
import 'profil.dart';
import 'update_note_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

final TextEditingController _searchController = TextEditingController();
String _searchKeyword = "";

class _NotesScreenState extends State<NotesScreen> {
  late DatabaseHelper handler;
  late Future<List<NoteModel>> notes;
  @override
  void initState() {
    super.initState();
    handler = DatabaseHelper();
    notes = handler.getNotes();
  }

  // Method to refresh the notes list
  void _refreshNotes() {
    setState(() {
      notes = handler.getNotes();
    });
  }

  void showDeleteDialog(BuildContext context, int noteId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note?'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              int result = await handler.deleteNote(noteId);
              if (!mounted) return;

              if (result > 0) {
                setState(() {
                  notes = handler.getNotes();
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Note deleted successfully!'),
                    backgroundColor: Colors.teal[400],
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Failed to delete note. Please try again.'),
                    backgroundColor: Colors.redAccent,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context); 
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Notes App"),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfilScreen(),
                ),
              ).then((_) => _refreshNotes());
            },
            icon: const Icon(Icons.person),
          ),
          Switch(
            value: themeProvider.getIsDarkTheme,
            onChanged: (value) {
              themeProvider.setDarkTheme(themeValue: value);
            },
          ),
          IconButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                ),
                // Hapus semua route sebelumnya
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateNoteScreen(),
            ),
          ).then((_) => _refreshNotes());
        },
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 15),
        child: Column(
          children: [
// textfield pencarian
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(6),
              ),
              child: TextFormField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchKeyword = value.trim();
                    if (_searchKeyword.isEmpty) {
                      notes = handler.getNotes();
                    } else {
                      notes = handler.searchNotes(_searchKeyword);
                    }
                  });
             },
                decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: "Search notes",
                    icon: Icon(Icons.search)),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<NoteModel>>(
                future: notes,
                builder: (BuildContext context,
                    AsyncSnapshot<List<NoteModel>> snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("No Data"));
                  } else {
                    final items = snapshot.data!;
                    return ListView.builder(
                      itemCount: items.length,
                      padding: const EdgeInsets.all(8),
                      itemBuilder: (context, index) {
                        final note = items[index];
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            elevation: 4,
                            shadowColor: Colors.black,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 6),
                              title: Text(
                                note.noteTitle,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              subtitle: Text(
                                DateFormat("yMMMd")
                                    .format(DateTime.parse(note.createdAt)),
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 13),
                              ),
                              onTap: () {
                              // Navigasi ke halaman lihat/update note
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        UpdateNoteScreen(note: note),
                                  ),
                                ).then((_) => _refreshNotes());
                              },
                              trailing: IconButton(
                                onPressed: () {
                                  showDeleteDialog(
                                      context, items[index].noteId!);
                                },
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
