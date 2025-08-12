import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:code_text_field/code_text_field.dart';
import 'package:highlight/languages/python.dart';
import 'package:highlight/languages/cpp.dart';
import 'package:highlight/languages/java.dart';
import 'package:highlight/languages/javascript.dart';
import 'package:highlight/languages/dart.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

class IDEHomePage extends StatefulWidget {
  const IDEHomePage({super.key});

  @override
  State<IDEHomePage> createState() => _IDEHomePageState();
}

class _IDEHomePageState extends State<IDEHomePage> {
  late CodeController _controller;
  final List<String> languages = ['python3', 'cpp17', 'java', 'dart', 'javascript'];
  String selectedLang = 'python3';
  String output = '';
  bool isLoading = false;
  bool isDarkMode = true;

  @override
  void initState() {
    super.initState();
    _controller = CodeController(
      text: '# Write your code here',
      language: python,
    );
  }

  void changeLanguage(String lang) {
    setState(() {
      selectedLang = lang;
      switch (lang) {
        case 'cpp17':
          _controller.language = cpp;
          break;
        case 'java':
          _controller.language = java;
          break;
        case 'javascript':
          _controller.language = javascript;
          break;
        case 'dart':
          _controller.language = dart;
          break;
        default:
          _controller.language = python;
      }
    });
  }

  Future<void> runCode() async {
    setState(() {
      isLoading = true;
      output = '';
    });

    try {
      final response = await http
          .post(
            Uri.parse('https://api.jdoodle.com/v1/execute'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'clientId': '75c36e680c2e347f93b36142a25fcb7f',
              'clientSecret': '57dca295cf394a48bb856aedd30565053a401f8ea2dd1928e18a7e18e61fc7c4',
              'script': _controller.text,
              'language': selectedLang,
              'versionIndex': '0',
              'stdin': '',
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        setState(() {
          output = decoded['output'] ?? 'No output';
        });
      } else {
        setState(() {
          output = 'HTTP Error: ${response.statusCode}\n${response.body}';
        });
      }
    } catch (e) {
      setState(() {
        output = 'Error: $e';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> saveFile() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/code_${DateTime.now().millisecondsSinceEpoch}.txt';
      final file = File(path);
      await file.writeAsString(_controller.text);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved to $path')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e')));
    }
  }

  Future<void> loadFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.any);
      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final content = await file.readAsString();
        setState(() {
          _controller.text = content;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Load failed: $e')));
    }
  }
// Add this helper inside your class
BoxDecoration _gradientBoxDecoration() {
  return BoxDecoration(
    gradient: const LinearGradient(
      colors: [Color(0xFF0000FF), Color(0xFFFF00FF)],
    ),
    borderRadius: BorderRadius.circular(20),
  );
}

  Shader _createGradientShader(Rect bounds) {
    return const LinearGradient(
      colors: [Color(0xFF0000FF), Color(0xFFFF00FF)],
    ).createShader(bounds);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = isDarkMode;
    final bgColor = isDark ? Colors.black87 : Colors.grey[200];
    final editorBg = isDark ? const Color(0xff222222) : const Color(0xffeeeeee);
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: _createGradientShader,
          child: const Text(
            'KAPIL IDE',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
        leading: ShaderMask(
          shaderCallback: _createGradientShader,
          child: const Icon(Icons.code, color: Colors.white),
        ),
        actions: [
          ShaderMask(
            shaderCallback: _createGradientShader,
            child: IconButton(
              tooltip: 'Toggle Theme',
              onPressed: () => setState(() => isDarkMode = !isDarkMode),
              icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode, color: Colors.white),
            ),
          ),
          ShaderMask(
            shaderCallback: _createGradientShader,
            child: IconButton(
              tooltip: 'Save File',
              onPressed: saveFile,
              icon: const Icon(Icons.save, color: Colors.white),
            ),
          ),
          ShaderMask(
            shaderCallback: _createGradientShader,
            child: IconButton(
              tooltip: 'Load File',
              onPressed: loadFile,
              icon: const Icon(Icons.folder_open, color: Colors.white),
            ),
          ),
        ],
      ),
      backgroundColor: bgColor,
      body: Column(
        children: [
         Padding(
  padding: const EdgeInsets.all(12.0),
  child: Container(
    decoration: _gradientBoxDecoration(),
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: DropdownButtonHideUnderline(
      child: DropdownButton2<String>(
        value: selectedLang,
        dropdownStyleData: DropdownStyleData(
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        buttonStyleData: const ButtonStyleData(
          height: 45,
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16),
        ),
        iconStyleData: const IconStyleData(
          icon: Icon(Icons.arrow_drop_down, color: Colors.white),
        ),
        items: languages
            .map((lang) => DropdownMenuItem(
                  value: lang,
                  child: Text(
                    lang.toUpperCase(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ))
            .toList(),
        onChanged: (lang) => changeLanguage(lang!),
      ),
    ),
  ),
),

Expanded(
  flex: 2,
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Stack(
      children: [
        // Gradient border layer
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0000FF), Color(0xFFFF00FF)],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        // Inner editor container
        Container(
          margin: const EdgeInsets.all(2.5), // thickness of the border
          decoration: BoxDecoration(
            color: editorBg,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(12),
          child: CodeField(
            controller: _controller,
            textStyle: const TextStyle(
              fontFamily: 'SourceCodePro',
              fontSize: 14,
              color: Color(0xfff8f8f2),
            ),
            expands: true,
            lineNumberStyle: const LineNumberStyle(
              width: 40,
              textAlign: TextAlign.right,
              textStyle: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      ],
    ),
  ),
),

          const SizedBox(height: 10),
          ShaderMask(
            shaderCallback: _createGradientShader,
            child: ElevatedButton.icon(
              onPressed: runCode,
              icon: const Icon(Icons.play_arrow, size: 24, color: Colors.white),
              label: const Text("Run Code", style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 10,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              width: double.infinity,
              color: Colors.black87,
              child: isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
                  : ShaderMask(
                      shaderCallback: _createGradientShader,
                      child: SingleChildScrollView(
                        child: Text(
                          output,
                          style: const TextStyle(
                            color: Colors.white,
                            fontFamily: 'Courier',
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
