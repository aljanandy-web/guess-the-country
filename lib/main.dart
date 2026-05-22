import 'dart:math';
import 'dart:async';

import 'package:flutter/material.dart';

void main() {
  runApp(const GuessTheCountryApp());
}

class GuessTheCountryApp extends StatelessWidget {
  const GuessTheCountryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Guess the Country',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A237E),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const GameScreen(),
    );
  }
}

/// Country dataset: each entry has a flagCDN country code and the country name.
/// Flag images are loaded from https://flagcdn.com/w320/{code}.png
final List<Map<String, String>> allCountries = [
  {'code': 'us', 'name': 'United States'},
  {'code': 'jp', 'name': 'Japan'},
  {'code': 'br', 'name': 'Brazil'},
  {'code': 'de', 'name': 'Germany'},
  {'code': 'au', 'name': 'Australia'},
  {'code': 'fr', 'name': 'France'},
  {'code': 'in', 'name': 'India'},
  {'code': 'ca', 'name': 'Canada'},
  {'code': 'mx', 'name': 'Mexico'},
  {'code': 'za', 'name': 'South Africa'},
  {'code': 'it', 'name': 'Italy'},
  {'code': 'kr', 'name': 'South Korea'},
  {'code': 'ar', 'name': 'Argentina'},
  {'code': 'eg', 'name': 'Egypt'},
  {'code': 'cn', 'name': 'China'},
  {'code': 'gb', 'name': 'United Kingdom'},
  {'code': 'ru', 'name': 'Russia'},
  {'code': 'ng', 'name': 'Nigeria'},
  {'code': 'se', 'name': 'Sweden'},
  {'code': 'tr', 'name': 'Turkey'},
];

const int totalQuestions = 10;

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();

  /// The list of questions used in the current game session.
  late List<Map<String, String>> _questions;

  /// Current question index (0-based).
  int _currentIndex = 0;

  /// Number of correct answers so far.
  int _score = 0;

  /// Whether the user has already answered the current question.
  bool _answered = false;

  /// Index (in the choices list) of the correct answer.
  int _correctChoiceIndex = 0;

  /// Index (in the choices list) the user tapped, or -1 if none.
  int _selectedChoiceIndex = -1;

  /// The four choices for the current question.
  late List<String> _choices;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  /// Resets all state and picks a fresh batch of questions.
  void _startNewGame() {
    final shuffled = List<Map<String, String>>.from(allCountries)
      ..shuffle(_random);
    _questions = shuffled.take(totalQuestions).toList();
    _currentIndex = 0;
    _score = 0;
    _answered = false;
    _selectedChoiceIndex = -1;
    _buildChoices();
  }

  /// Builds the four-choice list for the current question.
  /// The correct country is inserted at a random position among three
  /// randomly selected wrong answers. This guarantees exactly one correct
  /// option while keeping the order unpredictable each round.
  void _buildChoices() {
    final correctName = _questions[_currentIndex]['name']!;
    final wrong = allCountries
        .where((c) => c['name'] != correctName)
        .toList()
      ..shuffle(_random);
    final wrongNames = wrong.take(3).map((c) => c['name']!).toList();

    _choices = List<String>.from(wrongNames);
    _correctChoiceIndex = _random.nextInt(4);
    _choices.insert(_correctChoiceIndex, correctName);
  }

  /// Advances to the next question or shows the game-over dialog.
  void _nextQuestion() {
    if (_currentIndex + 1 >= totalQuestions) {
      _showGameOverDialog();
    } else {
      setState(() {
        _currentIndex++;
        _answered = false;
        _selectedChoiceIndex = -1;
        _buildChoices();
      });
    }
  }

  /// Called when the user taps a choice button.
  void _onAnswerTap(int index) {
    if (_answered) return;
    setState(() {
      _answered = true;
      _selectedChoiceIndex = index;
      if (index == _correctChoiceIndex) _score++;
    });
    // Brief delay so the user can see the color feedback before advancing.
    Timer(const Duration(seconds: 1), _nextQuestion);
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          title: const Text(
            'Game Over!',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.flag, size: 64, color: Color(0xFF1A237E)),
              const SizedBox(height: 16),
              Text(
                'Your Score',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                '$_score / $totalQuestions',
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A237E),
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  setState(_startNewGame);
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Play Again'),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = _questions[_currentIndex];
    final flagUrl = 'https://flagcdn.com/w320/${current['code']}.png';

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0D1B2A), // deep navy
              Color(0xFF1B2838),
              Color(0xFF1A237E), // deep indigo
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Score & Progress row ---
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInfoChip(
                      Icons.emoji_events,
                      '$_score/$totalQuestions',
                    ),
                    _buildInfoChip(
                      Icons.help_outline,
                      '${_currentIndex + 1}/$totalQuestions',
                    ),
                  ],
                ),
              ),

              // --- Question number label ---
              const SizedBox(height: 24),
              Text(
                'Question ${_currentIndex + 1}',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                  letterSpacing: 1.2,
                ),
              ),

              // --- Flag card ---
              const SizedBox(height: 12),
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Card(
                    elevation: 12,
                    shadowColor: Colors.black45,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.network(
                        flagUrl,
                        width: double.infinity,
                        fit: BoxFit.contain,
                        loadingBuilder: (_, child, progress) {
                          if (progress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                        errorBuilder: (_, _, _) => const Center(
                          child: Icon(Icons.flag, size: 64, color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // --- Prompt ---
              const SizedBox(height: 16),
              const Text(
                'Which country does this flag belong to?',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white70,
                ),
              ),

              // --- Choice buttons ---
              const SizedBox(height: 12),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ListView.separated(
                    itemCount: _choices.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (ctx, index) {
                      return _ChoiceButton(
                        label: _choices[index],
                        isCorrect: index == _correctChoiceIndex,
                        isSelected: index == _selectedChoiceIndex,
                        isAnswered: _answered,
                        onTap: () => _onAnswerTap(index),
                      );
                    },
                  ),
                ),
              ),

              // --- Bottom padding ---
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.amberAccent, size: 20),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

/// A single answer choice button with visual feedback.
/// Turns green on correct answer, red on wrong answer, resets otherwise.
class _ChoiceButton extends StatelessWidget {
  final String label;
  final bool isCorrect;
  final bool isSelected;
  final bool isAnswered;
  final VoidCallback onTap;

  const _ChoiceButton({
    required this.label,
    required this.isCorrect,
    required this.isSelected,
    required this.isAnswered,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;

    if (!isAnswered) {
      bgColor = Colors.white;
      textColor = const Color(0xFF1A237E);
    } else if (isSelected && isCorrect) {
      bgColor = Colors.green;
      textColor = Colors.white;
    } else if (isSelected && !isCorrect) {
      bgColor = Colors.redAccent;
      textColor = Colors.white;
    } else if (!isSelected && isCorrect) {
      // Show the correct answer highlighted when the user picked wrong.
      bgColor = Colors.green;
      textColor = Colors.white;
    } else {
      bgColor = Colors.white.withValues(alpha: 0.4);
      textColor = Colors.white70;
    }

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isAnswered ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          disabledBackgroundColor: bgColor,
          disabledForegroundColor: textColor,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: isAnswered ? 0 : 4,
          shadowColor: Colors.black38,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
