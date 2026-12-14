import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tik_tak_toe/themes/colors.dart';
import 'package:tik_tak_toe/themes/fontstyle.dart';

class GameScreen extends StatefulWidget {
  final bool isAI;
  final String playerSide;
  const GameScreen({super.key, required this.isAI, required this.playerSide});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const List<List<int>> _winPatterns = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  List<String> board = List.filled(9, '');
  List<int> winningTiles = [];
  String currentPlayer = 'X'; // X always starts
  String winner = '';
  int playerScore = 0;
  int aiScore = 0;
  String playerOneName = 'Player';
  String playerTwoName = 'AI';

  Timer? _aiTimer;

  /// True when it is the computer's turn (AI mode only).
  bool get _isAiTurn => widget.isAI && currentPlayer != widget.playerSide;

  @override
  void initState() {
    super.initState();
    if (!widget.isAI) {
      playerOneName = 'Player 1';
      playerTwoName = 'Player 2';
    }
    // If the human picked O, the AI (X) moves first.
    if (_isAiTurn) _scheduleAiMove();
  }

  @override
  void dispose() {
    _aiTimer?.cancel();
    super.dispose();
  }

  void _scheduleAiMove() {
    _aiTimer?.cancel();
    _aiTimer = Timer(const Duration(milliseconds: 500), aiMove);
  }

  /// Places the current player's mark and updates game state.
  /// Must be called inside setState.
  void _placeMark(int index) {
    board[index] = currentPlayer;

    final pattern = _findWinningPattern(currentPlayer);
    if (pattern != null) {
      winningTiles = pattern;
      winner = '$currentPlayer Wins!!!';
      if (currentPlayer == widget.playerSide) {
        playerScore++;
      } else {
        aiScore++;
      }
    } else if (!board.contains('')) {
      winner = 'Draw';
    } else {
      currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
      if (_isAiTurn) _scheduleAiMove();
    }
  }

  void makeMove(int index) {
    if (board[index] != '' || winner != '') return;
    if (_isAiTurn) return; // ignore taps while the AI is "thinking"

    setState(() => _placeMark(index));
  }

  void aiMove() {
    if (!mounted || winner != '' || !_isAiTurn) return;

    final bestMove = getBestMove();
    setState(() => _placeMark(bestMove));
  }

  int getBestMove() {
    final me = currentPlayer;
    final opponent = me == 'X' ? 'O' : 'X';

    // 1. Try to win
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        board[i] = me;
        final wins = _findWinningPattern(me) != null;
        board[i] = '';
        if (wins) return i;
      }
    }

    // 2. Try to block opponent
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        board[i] = opponent;
        final wins = _findWinningPattern(opponent) != null;
        board[i] = '';
        if (wins) return i;
      }
    }

    // 3. Center
    if (board[4] == '') return 4;

    // 4. Corners
    for (final corner in [0, 2, 6, 8]) {
      if (board[corner] == '') return corner;
    }

    // 5. Sides
    for (final side in [1, 3, 5, 7]) {
      if (board[side] == '') return side;
    }

    return 0; // fallback (board full; should not happen)
  }

  /// Pure check: returns the winning line for [player], or null.
  /// Has no side effects, so it is safe to use for AI look-ahead.
  List<int>? _findWinningPattern(String player) {
    for (final p in _winPatterns) {
      if (board[p[0]] == player &&
          board[p[1]] == player &&
          board[p[2]] == player) {
        return p;
      }
    }
    return null;
  }

  void resetBoard() {
    _aiTimer?.cancel(); // avoid a stale AI move firing after reset
    setState(() {
      board = List.filled(9, '');
      winningTiles = [];
      winner = '';
      currentPlayer = 'X'; // same as game start: X always goes first
      if (_isAiTurn) _scheduleAiMove();
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: Text("TIC TAC TOE", style: titlefont),
        centerTitle: true,
        backgroundColor: primaryColor,
        elevation: 8,
      ),
      backgroundColor: primaryColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.all(screenWidth * 0.05),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(playerOneName, style: normalTextStyle),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: lineColor,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey[400]!,
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: Text(
                          '$playerScore - $aiScore',
                          style: normalTextStyle,
                        ),
                      ),
                      Text(playerTwoName, style: normalTextStyle),
                    ],
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Card(
                    color: Colors.white,
                    elevation: 10,
                    margin: const EdgeInsets.all(20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 9,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                        ),
                        itemBuilder: (context, index) {
                          bool isWinnerTile = winningTiles.contains(index);
                          return GestureDetector(
                            onTap: () => makeMove(index),
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: index < 6
                                      ? const BorderSide(
                                          width: 1.5, color: Colors.green)
                                      : BorderSide.none,
                                  right: index % 3 != 2
                                      ? const BorderSide(
                                          width: 1.5, color: Colors.red)
                                      : BorderSide.none,
                                ),
                                color: isWinnerTile
                                    ? Colors.yellow[100]
                                    : Colors.transparent,
                              ),
                              child: Center(
                                child: board[index] == 'X'
                                    ? Image.asset('assets/images/cross.png',
                                        width: 60)
                                    : board[index] == 'O'
                                        ? Image.asset(
                                            'assets/images/circle.png',
                                            width: 60)
                                        : null,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Text(winner, style: normalTextStyle),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: resetBoard,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: boxColor,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Reset Game', style: buttonTextStyle),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}