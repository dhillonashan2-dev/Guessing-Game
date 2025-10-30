import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';

void main() {
  runApp(const HangmanGameApp());
}

class HangmanGameApp extends StatelessWidget {
  const HangmanGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hangman Word Guessing Game',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6A5ACD), // Slate Blue
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFF6A5ACD),
          secondary: const Color(0xFF9370DB),
          surface: const Color(0xFF1A0033),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.white,
        ),
      ),
      home: const HangmanGameScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HangmanGameScreen extends StatefulWidget {
  const HangmanGameScreen({super.key});

  @override
  State<HangmanGameScreen> createState() => _HangmanGameScreenState();
}

class _HangmanGameScreenState extends State<HangmanGameScreen>
    with TickerProviderStateMixin {
  // Game state variables
  String _currentWord = '';
  List<String> _guessedWord = [];
  Set<String> _guessedLetters = <String>{};
  Set<String> _wrongGuesses = <String>{};
  int _wrongGuessCount = 0;
  bool _gameWon = false;
  bool _gameLost = false;
  final int _maxWrongGuesses = 6;

  // Animation controllers for dynamic backgrounds
  late AnimationController _backgroundController;
  late AnimationController _secondaryController;
  late Animation<double> _backgroundAnimation;
  late Animation<double> _secondaryAnimation;
  
  // Word list for the game
  final List<String> _wordList = [
    'FLUTTER',
    'PROGRAMMING',
    'COMPUTER',
    'KEYBOARD',
    'MOUSE',
    'MONITOR',
    'SOFTWARE',
    'HARDWARE',
    'INTERNET',
    'WEBSITE',
    'APPLICATION',
    'DEVELOPMENT',
    'ALGORITHM',
    'DATABASE',
    'FUNCTION',
    'VARIABLE',
    'ARRAY',
    'OBJECT',
    'CLASS',
    'METHOD',
    'LOOP',
    'CONDITION',
    'STATEMENT',
    'BOOLEAN',
    'STRING',
    'INTEGER',
    'DOUBLE',
    'FLOAT',
    'CHAR',
    'BYTE',
    'MEMORY',
    'PROCESSOR',
    'GRAPHICS',
    'SOUND',
    'NETWORK',
    'PROTOCOL',
    'SERVER',
    'CLIENT',
    'FRAMEWORK',
    'LIBRARY',
    'PACKAGE',
    'MODULE',
    'IMPORT',
    'EXPORT',
    'RETURN',
    'PARAMETER',
    'ARGUMENT',
    'CONSTRUCTOR',
    'INHERITANCE',
    'POLYMORPHISM',
    'ENCAPSULATION',
  ];

  // Random number generator
  final Random _random = Random();

  // Dynamic color palettes for animated background
  List<List<Color>> get _colorPalettes => [
    // Cosmic Purple
    [const Color(0xFF1A0033), const Color(0xFF330066), const Color(0xFF4B0082)],
    // Ocean Blue
    [const Color(0xFF001122), const Color(0xFF003366), const Color(0xFF0066CC)],
    // Forest Green
    [const Color(0xFF001100), const Color(0xFF003300), const Color(0xFF006600)],
    // Sunset Orange
    [const Color(0xFF330011), const Color(0xFF660022), const Color(0xFF990033)],
    // Royal Purple
    [const Color(0xFF2D1B69), const Color(0xFF4B0082), const Color(0xFF6A5ACD)],
    // Deep Teal
    [const Color(0xFF002233), const Color(0xFF004466), const Color(0xFF006699)],
    // Midnight Navy
    [const Color(0xFF000033), const Color(0xFF000066), const Color(0xFF000099)],
    // Mystical Pink
    [const Color(0xFF330022), const Color(0xFF660044), const Color(0xFF990066)],
  ];

  List<Color> _getCurrentBackgroundColors() {
    final palette1Index = (_backgroundAnimation.value * (_colorPalettes.length - 1)).floor();
    final palette2Index = (palette1Index + 1) % _colorPalettes.length;
    
    final palette1 = _colorPalettes[palette1Index];
    final palette2 = _colorPalettes[palette2Index];
    
    final t = (_backgroundAnimation.value * (_colorPalettes.length - 1)) % 1.0;
    
    return [
      Color.lerp(palette1[0], palette2[0], t)!,
      Color.lerp(palette1[1], palette2[1], t)!,
      Color.lerp(palette1[2], palette2[2], t)!,
    ];
  }

  List<Color> _getSecondaryBackgroundColors() {
    final palette1Index = (_secondaryAnimation.value * (_colorPalettes.length - 1)).floor();
    final palette2Index = (palette1Index + 2) % _colorPalettes.length;
    
    final palette1 = _colorPalettes[palette1Index];
    final palette2 = _colorPalettes[palette2Index];
    
    final t = (_secondaryAnimation.value * (_colorPalettes.length - 1)) % 1.0;
    
    return [
      Color.lerp(palette1[0], palette2[0], t)!,
      Color.lerp(palette1[1], palette2[1], t)!,
      Color.lerp(palette1[2], palette2[2], t)!,
    ];
  }

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controllers for dynamic backgrounds
    _backgroundController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    
    _secondaryController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    );
    
    _backgroundAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _backgroundController,
      curve: Curves.easeInOut,
    ));
    
    _secondaryAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _secondaryController,
      curve: Curves.easeInOutSine,
    ));
    
    // Start the continuous animations
    _backgroundController.repeat(reverse: true);
    _secondaryController.repeat(reverse: true);
    
    _startNewGame();
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _secondaryController.dispose();
    super.dispose();
  }

  void _startNewGame() {
    setState(() {
      // Pick a random word
      _currentWord = _wordList[_random.nextInt(_wordList.length)];
      
      // Initialize guessed word with underscores
      _guessedWord = List.filled(_currentWord.length, '_');
      
      // Clear previous game data
      _guessedLetters.clear();
      _wrongGuesses.clear();
      _wrongGuessCount = 0;
      _gameWon = false;
      _gameLost = false;
    });
  }

  void _guessLetter(String letter) {
    // Convert to uppercase for consistency
    letter = letter.toUpperCase();
    
    // Check if letter was already guessed
    if (_guessedLetters.contains(letter)) {
      _showMessage('You already guessed "$letter"!');
      return;
    }
    
    setState(() {
      _guessedLetters.add(letter);
      
      if (_currentWord.contains(letter)) {
        // Correct guess - update all positions where this letter appears
        for (int i = 0; i < _currentWord.length; i++) {
          if (_currentWord[i] == letter) {
            _guessedWord[i] = letter;
          }
        }
        
        // Check if word is complete
        if (!_guessedWord.contains('_')) {
          _gameWon = true;
        }
      } else {
        // Wrong guess
        _wrongGuesses.add(letter);
        _wrongGuessCount++;
        
        // Check if game is lost
        if (_wrongGuessCount >= _maxWrongGuesses) {
          _gameLost = true;
          // Reveal the word
          _guessedWord = _currentWord.split('');
        }
      }
    });
    
    // Provide haptic feedback
    if (_currentWord.contains(letter)) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.orange,
      ),
    );
  }

  Widget _buildWordDisplay() {
    return AnimatedBuilder(
      animation: _backgroundAnimation,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(const Color(0xFF2D1B69), const Color(0xFF4A148C), _backgroundAnimation.value)!,
                Color.lerp(const Color(0xFF1A0E47), const Color(0xFF2E0854), _backgroundAnimation.value)!,
                Color.lerp(const Color(0xFF0F051F), const Color(0xFF1A0A2E), _backgroundAnimation.value)!,
              ],
              transform: GradientRotation(_backgroundAnimation.value * 0.5),
            ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          width: 2,
          color: Colors.transparent,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9370DB).withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 3,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 1,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFFA500)], // Gold gradient
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Text(
              '🔤 Guess the Word 🔤',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A0033),
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 8,
            children: _guessedWord.map((letter) {
              return Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: letter == '_'
                      ? const LinearGradient(
                          colors: [Color(0xFF4A4A4A), Color(0xFF2A2A2A)],
                        )
                      : const LinearGradient(
                          colors: [Color(0xFF00C851), Color(0xFF007E33)], // Green gradient
                        ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: letter == '_' 
                        ? Colors.white30 
                        : Colors.greenAccent.withOpacity(0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: letter == '_' 
                          ? Colors.grey.withOpacity(0.3)
                          : Colors.green.withOpacity(0.4),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    letter == '_' ? '?' : letter,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: letter == '_' ? Colors.white60 : Colors.white,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
        },
      );
  }

  Widget _buildGameStatus() {
    return AnimatedBuilder(
      animation: _secondaryAnimation,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _gameLost
                  ? [
                      Color.lerp(const Color(0xFF8B0000), const Color(0xFFFF1744), _secondaryAnimation.value)!,
                      Color.lerp(const Color(0xFF4A0000), const Color(0xFFD50000), _secondaryAnimation.value)!,
                      Color.lerp(const Color(0xFF2D0000), const Color(0xFFB71C1C), _secondaryAnimation.value)!,
                    ]
                  : _gameWon
                      ? [
                          Color.lerp(const Color(0xFF00C851), const Color(0xFF4CAF50), _secondaryAnimation.value)!,
                          Color.lerp(const Color(0xFF007E33), const Color(0xFF388E3C), _secondaryAnimation.value)!,
                          Color.lerp(const Color(0xFF004D1F), const Color(0xFF2E7D32), _secondaryAnimation.value)!,
                        ]
                      : [
                          Color.lerp(const Color(0xFF1E3A8A), const Color(0xFF3F51B5), _secondaryAnimation.value)!,
                          Color.lerp(const Color(0xFF1E40AF), const Color(0xFF5C6BC0), _secondaryAnimation.value)!,
                          Color.lerp(const Color(0xFF1D4ED8), const Color(0xFF7986CB), _secondaryAnimation.value)!,
                        ],
            ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _gameLost 
              ? Colors.redAccent 
              : _gameWon 
                  ? Colors.greenAccent 
                  : Colors.blueAccent,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: (_gameLost 
                ? Colors.red 
                : _gameWon 
                    ? Colors.green 
                    : Colors.blue).withOpacity(0.4),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.redAccent.withOpacity(0.5)),
                ),
                child: Column(
                  children: [
                    const Text(
                      '❌ Wrong Guesses',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$_wrongGuessCount',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.redAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.orangeAccent.withOpacity(0.5)),
                ),
                child: Column(
                  children: [
                    const Text(
                      '⏱️ Guesses Left',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_maxWrongGuesses - _wrongGuessCount}',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.orangeAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          if (_gameWon || _gameLost) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _gameWon 
                      ? [const Color(0xFFFFD700), const Color(0xFFFFA500), const Color(0xFFFF8C00)]
                      : [const Color(0xFFFF4444), const Color(0xFFCC0000), const Color(0xFF880000)],
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: (_gameWon ? Colors.amber : Colors.red).withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    _gameWon ? '🎉 CONGRATULATIONS! 🎉' : '💀 GAME OVER! 💀',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _gameWon ? 'You Won!' : 'You Lost!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: _gameWon ? Colors.white : Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white30),
              ),
              child: Text(
                'The word was: $_currentWord',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2.0,
                ),
              ),
            ),
          ],
        ],
      ),
    );
        },
      );
  }

  Widget _buildGuessedLetters() {
    return AnimatedBuilder(
      animation: _backgroundAnimation,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(const Color(0xFF2A2D3A), const Color(0xFF3A4D5A), _backgroundAnimation.value)!,
                Color.lerp(const Color(0xFF1F2232), const Color(0xFF2F3242), _backgroundAnimation.value)!,
                Color.lerp(const Color(0xFF161925), const Color(0xFF262935), _backgroundAnimation.value)!,
              ],
              transform: GradientRotation(_backgroundAnimation.value * 0.3),
            ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.2),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00D4AA), Color(0xFF00A693)], // Teal gradient
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Text(
              '📝 Guessed Letters 📝',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          if (_guessedLetters.isNotEmpty) ...[
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _guessedLetters.map((letter) {
                bool isWrong = _wrongGuesses.contains(letter);
                return Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isWrong 
                          ? [const Color(0xFFFF6B6B), const Color(0xFFEE5A24)]
                          : [const Color(0xFF00C851), const Color(0xFF007E33)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isWrong ? Colors.redAccent : Colors.greenAccent,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isWrong ? Colors.red : Colors.green).withOpacity(0.4),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      letter,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white30),
              ),
              child: const Text(
                '✨ No letters guessed yet ✨',
                style: TextStyle(
                  color: Colors.white60,
                  fontStyle: FontStyle.italic,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ],
      ),
    );
        },
      );
  }

  Widget _buildLetterInput() {
    if (_gameWon || _gameLost) {
      return Container(
        padding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF667eea), // Light Purple Blue
                Color(0xFF764ba2), // Purple
                Color(0xFF667eea), // Back to Light Purple Blue
              ],
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withOpacity(0.4),
                blurRadius: 20,
                spreadRadius: 3,
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _startNewGame,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.refresh_rounded, color: Colors.white, size: 24),
                SizedBox(width: 12),
                Text(
                  '🎮 Play Again 🎮',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF9A9E), Color(0xFFFECACA)], // Pink gradient
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Text(
              '⌨️ Choose a Letter ⌨️',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A0033),
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          // Alphabet keyboard
          _buildAlphabetKeyboard(),
          
          const SizedBox(height: 20),
          
          // Text input as alternative
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4A90E2), Color(0xFF357ABD)], // Blue gradient
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.3),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            padding: const EdgeInsets.all(2),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1A0033),
                borderRadius: BorderRadius.circular(13),
              ),
              child: TextField(
                maxLength: 1,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                decoration: InputDecoration(
                  hintText: '✨ Type a letter ✨',
                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 16),
                  counterText: '',
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(16),
                ),
                onSubmitted: (value) {
                  if (value.isNotEmpty && RegExp(r'^[a-zA-Z]$').hasMatch(value)) {
                    _guessLetter(value);
                  }
                },
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlphabetKeyboard() {
    const String alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2C3E50), // Dark Blue Gray
            Color(0xFF3498DB), // Blue
            Color(0xFF9B59B6), // Purple
            Color(0xFF2C3E50), // Back to Dark Blue Gray
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: alphabet.split('').map((letter) {
          bool isGuessed = _guessedLetters.contains(letter);
          bool isWrong = _wrongGuesses.contains(letter);
          
          return Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isGuessed 
                    ? (isWrong 
                        ? [const Color(0xFFFF6B6B), const Color(0xFFEE5A24)]
                        : [const Color(0xFF00C851), const Color(0xFF007E33)])
                    : [const Color(0xFF667eea), const Color(0xFF764ba2)],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isGuessed 
                    ? (isWrong ? Colors.redAccent : Colors.greenAccent)
                    : Colors.white.withOpacity(0.3),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isGuessed 
                      ? (isWrong ? Colors.red : Colors.green)
                      : Colors.purple).withOpacity(0.4),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: isGuessed ? null : () => _guessLetter(letter),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: Colors.white,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                letter,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: Listenable.merge([_backgroundAnimation, _secondaryAnimation]),
        builder: (context, child) {
          final primaryColors = _getCurrentBackgroundColors();
          final secondaryColors = _getSecondaryBackgroundColors();
          
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  primaryColors[0],
                  Color.lerp(primaryColors[1], secondaryColors[0], 0.3)!,
                  Color.lerp(primaryColors[2], secondaryColors[1], 0.5)!,
                  secondaryColors[2],
                ],
                stops: const [0.0, 0.3, 0.7, 1.0],
                transform: GradientRotation(_secondaryAnimation.value * 6.28), // Full rotation
              ),
            ),
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                title: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF9370DB), // Medium Slate Blue
                        Color(0xFF6A5ACD), // Slate Blue
                        Color(0xFF4B0082), // Indigo
                      ],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withOpacity(0.3),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Text(
                    '🎯 HANGMAN GAME 🎮',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      letterSpacing: 1.2,
                      color: Colors.white,
                    ),
                  ),
                ),
                backgroundColor: Colors.transparent,
                elevation: 0,
                centerTitle: true,
                actions: [
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B6B), Color(0xFFEE5A24)], // Coral gradient
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withOpacity(0.3),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              backgroundColor: const Color(0xFF2D1B69),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              title: const Text(
                                '🎮 New Game',
                                style: TextStyle(color: Colors.white),
                              ),
                              content: const Text(
                                'Are you sure you want to start a new game?',
                                style: TextStyle(color: Colors.white70),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text(
                                    'Cancel',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFF9370DB), Color(0xFF6A5ACD)],
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                      _startNewGame();
                                    },
                                    child: const Text(
                                      'New Game',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                      tooltip: 'New Game',
                    ),
                  ),
                ],
              ),
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    _buildWordDisplay(),
                    _buildGameStatus(),
                    _buildGuessedLetters(),
                    _buildLetterInput(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}


