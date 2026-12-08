import 'dart:math';

import 'package:flutter/material.dart';

void main() => runApp(const NumberGeneratorApp());

class NumberGeneratorApp extends StatelessWidget {
  const NumberGeneratorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Number Generator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const int totalRounds = 10; // "10 times" in the sketch
  static const int minNumber = 1; // range 1 - 100
  static const int maxNumber = 100;

  final Random _random = Random();

  int _leftNumber = 0; // number shown in the left box
  int _rightNumber = 0; // hidden number, revealed after the guess
  int _round = 1;
  int _correct = 0;
  int _incorrect = 0;
  bool _revealed = false;
  bool? _lastGuessCorrect;

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  int _randomNumber() => minNumber + _random.nextInt(maxNumber - minNumber + 1);

  /// Generates two different random numbers for the new round.
  void _newRound() {
    _leftNumber = _randomNumber();
    do {
      _rightNumber = _randomNumber();
    } while (_rightNumber == _leftNumber);
    _revealed = false;
    _lastGuessCorrect = null;
  }

  bool get _gameOver => _round > totalRounds;

  /// [guessHigher] = true  -> player thinks right number > left number
  /// [guessHigher] = false -> player thinks right number < left number
  void _makeGuess(bool guessHigher) {
    if (_revealed || _gameOver) return;
    final bool isHigher = _rightNumber > _leftNumber;
    final bool isCorrect = guessHigher == isHigher;

    setState(() {
      _revealed = true;
      _lastGuessCorrect = isCorrect;
      if (isCorrect) {
        _correct++;
      } else {
        _incorrect++;
      }
    });
  }

  void _next() {
    setState(() {
      _round++;
      if (!_gameOver) _newRound();
    });
  }

  void _restart() {
    setState(() {
      _round = 1;
      _correct = 0;
      _incorrect = 0;
      _newRound();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Number Generator'), centerTitle: true),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                _gameOver ? 'Game Over' : 'Round $_round / $totalRounds',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (_gameOver ? totalRounds : _round - 1) / totalRounds,
              ),
              const SizedBox(height: 32),
              if (!_gameOver) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _NumberBox(
                      label: 'Current',
                      value: '$_leftNumber',
                      size: 110,
                    ),
                    _NumberBox(
                      label: 'Next',
                      value: _revealed ? '$_rightNumber' : '?',
                      size: 140,
                      color: _lastGuessCorrect == null
                          ? null
                          : (_lastGuessCorrect!
                                ? Colors.green.shade100
                                : Colors.red.shade100),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 28,
                  child: _lastGuessCorrect == null
                      ? Text(
                          'Will the next number be higher or lower?',
                          style: theme.textTheme.bodyMedium,
                        )
                      : Text(
                          _lastGuessCorrect! ? 'Correct!' : 'Incorrect!',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: _lastGuessCorrect!
                                ? Colors.green.shade700
                                : Colors.red.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
                const SizedBox(height: 16),
                if (!_revealed)
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _makeGuess(true),
                          icon: const Icon(Icons.arrow_upward),
                          label: const Text('Higher'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: () => _makeGuess(false),
                          icon: const Icon(Icons.arrow_downward),
                          label: const Text('Lower'),
                        ),
                      ),
                    ],
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _next,
                      child: Text(
                        _round == totalRounds ? 'See Result' : 'Next Round',
                      ),
                    ),
                  ),
              ],
              const Spacer(),
              // Result section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('Result', style: theme.textTheme.titleLarge),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text(
                            'Correct : $_correct',
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            'Incorrect : $_incorrect',
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                      if (_gameOver) ...[
                        const SizedBox(height: 16),
                        Text(
                          _correct > _incorrect ? 'You Won!' : 'You Lose!',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: _correct > _incorrect
                                ? Colors.green.shade700
                                : Colors.red.shade700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _restart,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Play Again'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumberBox extends StatelessWidget {
  const _NumberBox({
    required this.label,
    required this.value,
    required this.size,
    this.color,
  });

  final String label;
  final String value;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(label, style: theme.textTheme.labelLarge),
        const SizedBox(height: 6),
        Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color ?? theme.colorScheme.surfaceContainerHighest,
            border: Border.all(color: theme.colorScheme.outline, width: 2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            value,
            style: theme.textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
