import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  List<String> subjects = [];
  final TextEditingController subjectController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadSubjects();
  }

  Future<void> saveSubjects() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList("subjects", subjects);
  }

  Future<void> loadSubjects() async {
    final prefs = await SharedPreferences.getInstance();
    subjects = prefs.getStringList("subjects") ?? [];
    setState(() {});
  }

  void addSubjectDialog() {

    showDialog(
        context: context,
        builder: (context){

          return AlertDialog(

            title: const Text("Add Subject"),

            content: TextField(
              controller: subjectController,
              decoration: const InputDecoration(
                  hintText: "Enter subject name"
              ),
            ),

            actions: [

              TextButton(
                onPressed: (){
                  Navigator.pop(context);
                },
                child: const Text("Cancel"),
              ),

              TextButton(
                onPressed: (){
                  setState(() {
                    subjects.add(subjectController.text);
                  });

                  subjectController.clear();
                  saveSubjects();

                  Navigator.pop(context);
                },
                child: const Text("Add"),
              )

            ],
          );
        }
    );
  }

  void deleteSubject(int index){
    setState(() {
      subjects.removeAt(index);
    });

    saveSubjects();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Subjects"),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: addSubjectDialog,
        child: const Icon(Icons.add),
      ),

      body: subjects.isEmpty
          ? const Center(child: Text("No Subjects Added"))
          : ListView.builder(

        itemCount: subjects.length,

        itemBuilder: (context,index){

          return Card(

            margin: const EdgeInsets.symmetric(horizontal: 16,vertical: 8),

            child: ListTile(

              leading: const Icon(Icons.book),

              title: Text(subjects[index]),

              onTap: (){
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context)=>SubjectScreen(
                            subjectName: subjects[index]
                        )
                    )
                );
              },

              trailing: IconButton(
                icon: const Icon(Icons.delete,color: Colors.red),
                onPressed: (){
                  deleteSubject(index);
                },
              ),

            ),
          );
        },
      ),
    );
  }
}

class SubjectScreen extends StatefulWidget {

  final String subjectName;

  const SubjectScreen({super.key,required this.subjectName});

  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {

  List<Map<String,dynamic>> notes = [];

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  Future<void> saveNotes() async {

    final prefs = await SharedPreferences.getInstance();

    String data = jsonEncode(notes);

    prefs.setString("notes_${widget.subjectName}", data);
  }

  Future<void> loadNotes() async {

    final prefs = await SharedPreferences.getInstance();

    String? data = prefs.getString("notes_${widget.subjectName}");

    if(data!=null){
      notes = List<Map<String,dynamic>>.from(jsonDecode(data));
    }

    setState(() {});
  }

  void uploadFile() async {

    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if(result!=null){

      File originalFile = File(result.files.single.path!);

      final directory = await getApplicationDocumentsDirectory();

      String newPath = "${directory.path}/${result.files.single.name}";

      File savedFile = await originalFile.copy(newPath);

      setState(() {

        notes.add({
          "name":result.files.single.name,
          "path":savedFile.path
        });

      });

      saveNotes();
    }
  }

  void deleteNote(int index){

    setState(() {
      notes.removeAt(index);
    });

    saveNotes();
  }

  void openFile(String path){
    OpenFile.open(path);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text(widget.subjectName),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: uploadFile,
        child: const Icon(Icons.upload_file),
      ),

      body: notes.isEmpty
          ? const Center(child: Text("No Files Uploaded"))
          : ListView.builder(

          itemCount: notes.length,

          itemBuilder: (context,index){

            return Card(

              margin: const EdgeInsets.symmetric(horizontal: 16,vertical: 8),

              child: ListTile(

                leading: const Icon(Icons.picture_as_pdf),

                title: Text(notes[index]["name"]),

                onTap: (){
                  openFile(notes[index]["path"]);
                },

                trailing: IconButton(
                  icon: const Icon(Icons.delete,color: Colors.red),
                  onPressed: (){
                    deleteNote(index);
                  },
                ),
              ),
            );
          }
      ),
    );
  }
}