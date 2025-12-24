import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../menudrawer/menudrawer.dart';

class PsychometricScreen extends StatefulWidget {
  const PsychometricScreen({super.key});

  @override
  State<PsychometricScreen> createState() => _PsychometricScreenState();
}

class _PsychometricScreenState extends State<PsychometricScreen> {
  int _currentIndex = 0;
  final Map<int, int> _answers = {}; // Index -> Score

  // 📝 QUESTIONS LIST
  final List<Map<String, dynamic>> _questions = [
    {
      "question": "How do you handle tight deadlines?",
      "options": [
        {"text": "I panic but get it done.", "score": 1},
        {"text": "I prioritize and focus on key tasks.", "score": 3},
        {"text": "I ask for an extension immediately.", "score": 0},
        {"text": "I work best under pressure.", "score": 2},
      ],
    },
    {
      "question": "When faced with a complex problem, you usually:",
      "options": [
        {"text": "Break it down into smaller parts.", "score": 3},
        {"text": "Look for a similar solved problem.", "score": 2},
        {"text": "Ask someone else to solve it.", "score": 0},
        {"text": "Try different things until something works.", "score": 1},
      ],
    },
    {
      "question": "In a team, you prefer to:",
      "options": [
        {"text": "Lead and delegate tasks.", "score": 3},
        {"text": "Follow instructions precisely.", "score": 2},
        {"text": "Work independently on my part.", "score": 1},
        {"text": "Avoid group work if possible.", "score": 0},
      ],
    },
    {
      "question": "How do you react to constructive criticism?",
      "options": [
        {"text": "I take it personally and get upset.", "score": 0},
        {"text": "I listen and try to improve.", "score": 3},
        {"text": "I ignore it if I don't agree.", "score": 1},
        {"text": "I explain why I did it my way.", "score": 2},
      ],
    },
    {
      "question": "Which environment do you prefer?",
      "options": [
        {"text": "Fast-paced and changing.", "score": 3},
        {"text": "Structured and predictable.", "score": 2},
        {"text": "Quiet and solitary.", "score": 1},
        {"text": "Relaxed with no deadlines.", "score": 0},
      ],
    },
  ];

  void _nextQuestion(int score) {
    setState(() {
      _answers[_currentIndex] = score;
      if (_currentIndex < _questions.length - 1) {
        _currentIndex++;
      } else {
        _showResults();
      }
    });
  }

  void _showResults() {
    int totalScore = _answers.values.fold(0, (sum, score) => sum + score);
    int maxScore = _questions.length * 3;
    double percentage = (totalScore / maxScore) * 100;

    String trait;
    String description;

    if (percentage > 80) {
      trait = "Natural Leader 🦁";
      description = "You are decisive, strategic, and thrive in dynamic environments. You tackle problems head-on and lead by example.";
    } else if (percentage > 60) {
      trait = "Analytical Solver 🧠";
      description = "Use logic and structure to solve problems. You are a reliable team player who values efficiency.";
    } else if (percentage > 40) {
      trait = "Creative Thinker 🎨";
      description = "You prefer flexibility and independent work. You bring unique perspectives but may dislike rigid structures.";
    } else {
      trait = "Developing Professional 🌱";
      description = "You are learning your strengths. Focus on building resilience and adaptability in professional settings.";
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(30),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 30),
            Text("Assessment Complete!", style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
            const SizedBox(height: 20),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 120,
                  width: 120,
                  child: CircularProgressIndicator(
                    value: percentage / 100,
                    strokeWidth: 10,
                    backgroundColor: Colors.blue.withOpacity(0.1),
                    valueColor: const AlwaysStoppedAnimation(Colors.blueAccent),
                  ),
                ),
                Text("${percentage.toInt()}%", style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 30),
            Text(trait, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(description, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600, height: 1.5)),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    _currentIndex = 0;
                    _answers.clear();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text("Retake Test"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentIndex];
    final theme = Theme.of(context);
    double progress = (_currentIndex + 1) / _questions.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("Psychometric Test", style: GoogleFonts.poppins(color: Colors.black87, fontWeight: FontWeight.w600)),
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.sort, color: Colors.blueAccent, size: 28),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 📊 PROGRESS BAR
              Text("Question ${_currentIndex + 1}/${_questions.length}", style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey.shade200,
                color: Colors.blueAccent,
                borderRadius: BorderRadius.circular(10),
                minHeight: 8,
              ),
              
              const SizedBox(height: 40),

              // ❓ QUESTION
              Text(
                question['question'],
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 40),

              // 🔠 OPTIONS
              Expanded(
                child: ListView.separated(
                  itemCount: question['options'].length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final option = question['options'][index];
                    return InkWell(
                      onTap: () => _nextQuestion(option['score']),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade200),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 24,
                              width: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.grey.shade300, width: 2),
                              ),
                              child: const Center(child: Icon(Icons.circle, size: 12, color: Colors.transparent)), // Selection indicator placeholder
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                option['text'],
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
