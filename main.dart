import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

void main() {
  runApp(AssistEdApp());
}


class AssistEdApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AssistEd',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
        textTheme: TextTheme(
          bodyMedium: TextStyle(color: Colors.black), // All text black
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
      ),
      themeMode: ThemeMode.light,
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Speech to Text
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _capturedText = "Press mic to start listening...";

  // Text to Speech
  final FlutterTts _flutterTts = FlutterTts();
  String _ttsInput = "";

  // Accessibility
  double _fontSize = 18;
  bool _highContrast = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  // STT
  void _startListening() async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() => _isListening = true);
      _speech.listen(onResult: (result) {
        setState(() {
          _capturedText = result.recognizedWords;
        });
      });
    }
  }

  void _stopListening() {
    setState(() => _isListening = false);
    _speech.stop();
  }

  // TTS
  void _speakText(String text) async {
    await _flutterTts.speak(text);
  }

  // Accessibility controls
  void _toggleContrast() {
    setState(() {
      _highContrast = !_highContrast;
    });
  }

  void _increaseFont() {
    setState(() {
      _fontSize += 2;
    });
  }

  void _decreaseFont() {
    setState(() {
      if (_fontSize > 12) _fontSize -= 2;
    });
  }

  // Quiz Data
  int _quizIndex = 0;
  List<Map<String, Object>> _quizQuestions = [
    {
      "question": "What is 2 + 2?",
      "answer": "4",
      "hint": "It is an even number."
    },
    {
      "question": "What is the capital of France?",
      "answer": "Paris",
      "hint": "City of lights."
    },
    {
      "question": "Who wrote the national anthem of India?",
      "answer": "Rabindranath Tagore",
      "hint": "He also won a Nobel Prize."
    },
    {
      "question": "What is the boiling point of water (°C)?",
      "answer": "100",
      "hint": "Three digits."
    },
    {
      "question": "Which planet is known as the Red Planet?",
      "answer": "Mars",
      "hint": "It is named after a Roman god of war."
    },
  ];

  String _userAnswer = "";
  String _feedback = "";

  void _checkAnswer() {
    String correct = _quizQuestions[_quizIndex]["answer"] as String;
    setState(() {
      if (_userAnswer.trim().toLowerCase() == correct.toLowerCase()) {
        _feedback = "✅ Correct!";
        _speakText("Correct! Well done.");
      } else {
        _feedback =
            "❌ Try again. Hint: " + (_quizQuestions[_quizIndex]["hint"] as String);
        _speakText("Try again. Here's a hint.");
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      _quizIndex = (_quizIndex + 1) % _quizQuestions.length;
      _userAnswer = "";
      _feedback = "";
    });
    _speakText("Next question. " +
        (_quizQuestions[_quizIndex]["question"] as String));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _highContrast ? Colors.black : Colors.white,
      appBar: AppBar(
        title: Text("AssistEd"),
        actions: [
          IconButton(
              onPressed: _toggleContrast,
              icon: Icon(Icons.contrast, color: Colors.yellow)),
          IconButton(
              onPressed: _increaseFont,
              icon: Icon(Icons.text_increase, color: Colors.green)),
          IconButton(
              onPressed: _decreaseFont,
              icon: Icon(Icons.text_decrease, color: Colors.red)),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Speech-to-Text Captions
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              color: _highContrast ? Colors.yellow.shade200 : Colors.blue.shade50,
              child: ListTile(
                title: Text("Live Captions",
                    style: TextStyle(
                        fontSize: _fontSize, fontWeight: FontWeight.bold)),
                subtitle: Text(
                  _capturedText,
                  style: TextStyle(fontSize: _fontSize, color: Colors.black),
                ),
                trailing: IconButton(
                  icon: Icon(_isListening ? Icons.mic : Icons.mic_none,
                      color: Colors.red),
                  onPressed: _isListening ? _stopListening : _startListening,
                ),
              ),
            ),
            SizedBox(height: 20),

            // Quiz Section
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              color:
              _highContrast ? Colors.orange.shade200 : Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      _quizQuestions[_quizIndex]["question"] as String,
                      style: TextStyle(
                          fontSize: _fontSize,
                          fontWeight: FontWeight.bold,
                          color: Colors.black),
                    ),
                    TextField(
                      decoration: InputDecoration(
                          labelText: "Your Answer",
                          labelStyle: TextStyle(color: Colors.black)),
                      onChanged: (value) => _userAnswer = value,
                      style: TextStyle(color: Colors.black),
                    ),
                    SizedBox(height: 10),
                    ElevatedButton(
                        onPressed: _checkAnswer, child: Text("Check Answer")),
                    ElevatedButton(
                        onPressed: _nextQuestion, child: Text("Next Question")),
                    SizedBox(height: 10),
                    Text(_feedback,
                        style: TextStyle(
                            fontSize: _fontSize,
                            color: _feedback.contains("Correct")
                                ? Colors.green
                                : Colors.red)),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            // 🔊 Text-to-Speech Section
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              color: _highContrast ? Colors.purple.shade200 : Colors.purple.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text("Text to Speech",
                        style: TextStyle(
                            fontSize: _fontSize,
                            fontWeight: FontWeight.bold,
                            color: Colors.black)),
                    TextField(
                      decoration: InputDecoration(
                          labelText: "Enter text to speak",
                          labelStyle: TextStyle(color: Colors.black)),
                      onChanged: (value) => _ttsInput = value,
                      style: TextStyle(color: Colors.black),
                    ),
                    SizedBox(height: 10),
                    ElevatedButton(
                        onPressed: () => _speakText(_ttsInput),
                        child: Text("Speak Now")),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            _speakText("Welcome to AssistEd App. Let's start learning!"),
        child: Icon(Icons.volume_up),
      ),
    );
  }
}
