import 'dart:io';
import 'dart:async';    
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart'; 

import '../constants/colors.dart';
import '../widgets/game_bottom_nav.dart';
import '../widgets/game_dialogs.dart';
import '../services/robot_ai.dart';
import '../services/sound_service.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  // Variables del juego
  bool oTurn = true;
  String resultDeclaration = '';
  List<String> displayXO = ['', '', '', '', '', '', '', '', ''];
  int oScore = 0;
  int xScore = 0;
  GameDifficulty currentDifficulty = GameDifficulty.easy; 
  
  late SharedPreferences _prefs;
  bool _isInitializing = true;
  
  // ----------------------------------------------------
  // --- LÓGICA DE PERSISTENCIA (ACTUALIZADA) ---
  // ----------------------------------------------------

  @override
  void initState() {
    super.initState();
    _loadGameData();
  }

  // Guarda todos los datos: puntajes, dificultad, tablero y turno.
  Future<void> _saveGameData() async {
    await _prefs.setInt('oScore', oScore);
    await _prefs.setInt('xScore', xScore);
    await _prefs.setInt('difficulty', currentDifficulty.index);

    // 🎯 NUEVO: Guardar el estado del tablero y el turno
    await _prefs.setStringList('displayXO', displayXO);
    await _prefs.setBool('oTurn', oTurn);
  }

  // Limpia solo el estado del juego (tablero y turno guardados)
  Future<void> _clearSavedBoard() async {
    await _prefs.remove('displayXO');
    await _prefs.remove('oTurn');
  }

  // Carga todos los datos al iniciar la app
  Future<void> _loadGameData() async {
    _prefs = await SharedPreferences.getInstance();
    
    if (mounted) {
      setState(() {
        // 1. Cargar Datos Permanentes (Scores y Dificultad)
        oScore = _prefs.getInt('oScore') ?? 0;
        xScore = _prefs.getInt('xScore') ?? 0;
        
        final int difficultyIndex = _prefs.getInt('difficulty') ?? 0;
        currentDifficulty = GameDifficulty.values.length > difficultyIndex
            ? GameDifficulty.values[difficultyIndex]
            : GameDifficulty.easy;

        // 2. Cargar Estado de la Partida (Tablero y Turno)
        final List<String>? savedBoard = _prefs.getStringList('displayXO');
        final bool? savedTurn = _prefs.getBool('oTurn');

        // Solo cargar si hay un tablero guardado y NO está vacío (es un juego en progreso)
        if (savedBoard != null && savedBoard.any((cell) => cell.isNotEmpty)) {
            displayXO = savedBoard;
            oTurn = savedTurn ?? true;
        } else {
            // Si no hay juego guardado (o ya terminó), iniciar limpio
            displayXO = ['', '', '', '', '', '', '', '', ''];
            oTurn = true;
        }

        _isInitializing = false; 
        
        // 3. Manejar el turno del Robot
        if (displayXO.contains('') && !oTurn) {
          _robotMove();
        }
      });
    }
  }

  // ----------------------------------------------------
  // --- WIDGETS AUXILIARES (Sin Cambios) ---
  // ----------------------------------------------------
  Widget _buildScoreColumn(String label, int score) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.coiny(fontSize: 18, color: Colors.white)),
        Text('$score', style: GoogleFonts.coiny(fontSize: 24, color: Colors.white, letterSpacing: 2)),
      ],
    );
  }

  Widget _buildInfoPanel(Orientation orientation) {
    final double vSpacing = orientation == Orientation.portrait ? 15 : 8; 
    final double hSpacing = orientation == Orientation.portrait ? 60 : 30;

    return Column(
      mainAxisAlignment: orientation == Orientation.landscape 
          ? MainAxisAlignment.spaceEvenly 
          : MainAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Tic Tac Toe', style: GoogleFonts.coiny(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold)),
            Text('Difficulty: ${RobotAI.getDifficultyDisplayName(currentDifficulty)}', style: GoogleFonts.coiny(fontSize: 14, color: Colors.white)),
          ],
        ),
        SizedBox(height: vSpacing),

        Container(
          padding: EdgeInsets.symmetric(vertical: vSpacing),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildScoreColumn('You', oScore),
              SizedBox(width: hSpacing),
              _buildScoreColumn('Robot', xScore),
            ],
          ),
        ),
        
        SizedBox(height: vSpacing),

        Column(
          children: [
            Text(
              resultDeclaration,
              style: GoogleFonts.coiny(fontSize: 20, color: Colors.white, letterSpacing: 2),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: vSpacing),
            if (resultDeclaration.isNotEmpty)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: MainColor.accentColor,
                  foregroundColor: MainColor.primaryColor,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                ),
                onPressed: _clearBoard,
                child: Text('Play Again!', style: GoogleFonts.coiny(fontSize: 16)),
              ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildBoard() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Center(
          child: AspectRatio(
            aspectRatio: 1.0, 
            child: GridView.builder(
              itemCount: 9,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 0,
                crossAxisSpacing: 0,
              ),
              itemBuilder: (BuildContext context, int index) {
                final bool isRightColumn = index % 3 == 2;
                final bool isBottomRow = index >= 6;
                
                final Border border = Border(
                  right: isRightColumn ? BorderSide.none : const BorderSide(color: Colors.white, width: 4),
                  bottom: isBottomRow ? BorderSide.none : const BorderSide(color: Colors.white, width: 4),
                );

                return GestureDetector(
                  onTap: () => _tapped(index), 
                  child: Container(
                    decoration: BoxDecoration(
                      border: border,
                      color: MainColor.primaryColor,
                    ),
                    child: Center(
                      child: _buildXOImage(displayXO[index]), 
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildXOImage(String symbol) {
    if (symbol == 'X') {
      return Padding(
        padding: const EdgeInsets.all(10.0),
        child: Image.asset('assets/images/x.png', fit: BoxFit.contain),
      );
    } else if (symbol == 'O') {
      return Padding(
        padding: const EdgeInsets.all(10.0),
        child: Image.asset('assets/images/o.png', fit: BoxFit.contain),
      );
    }
    return Container();
  }


  // ----------------------------------------------------
  // --- MÉTODO BUILD PRINCIPAL (Sin Cambios) ---
  // ----------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      body: SafeArea(
        child: _isInitializing 
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : OrientationBuilder(
                builder: (context, orientation) {
                  if (orientation == Orientation.portrait) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      child: Column(
                        children: [
                          _buildInfoPanel(orientation),
                          _buildBoard(),
                        ],
                      ),
                    );
                  } else {
                    return Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 1,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              child: _buildInfoPanel(orientation),
                            ),
                          ),
                          
                          Expanded(
                            flex: 1,
                            child: _buildBoard(),
                          ),
                        ],
                      ),
                    );
                  }
                },
              ),
      ),
      bottomNavigationBar: SafeArea(
        child: GameBottomNav(
          onNewGame: _newGame,
          onChangeDifficulty: _changeDifficulty,
          onQuitGame: _quitGame,
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // --- LÓGICA DEL JUEGO (Actualizada para Persistencia) ---
  // ----------------------------------------------------

  void _tapped(int index) {
    if (displayXO[index] != '') return;

    SoundService.playPlayerMoveWithHaptic(); 

    setState(() {
      displayXO[index] = 'O';
      oTurn = false;
      _checkWinner();
      _saveGameData(); // ⬅️ Guardar estado después del movimiento
    });

    if (resultDeclaration.isEmpty && displayXO.contains('')) {
      Future.delayed(const Duration(milliseconds: 1000), _robotMove);
    }
  }

  void _robotMove() {
    if (resultDeclaration.isNotEmpty || !mounted) return;
    int robotChoice = RobotAI.getMove(displayXO, currentDifficulty);

    if (robotChoice != -1) {
      SoundService.playRobotMoveWithHaptic();
      setState(() {
        displayXO[robotChoice] = 'X';
        oTurn = true;
        _checkWinner();
        _saveGameData(); // ⬅️ Guardar estado después del movimiento del robot
      });
    }
  }

  void _checkWinner() {
    final winPatterns = const [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], 
      [0, 3, 6], [1, 4, 7], [2, 5, 8], 
      [0, 4, 8], [2, 4, 6]
    ];

    for (final pattern in winPatterns) {
      final a = pattern[0], b = pattern[1], c = pattern[2];
      if (displayXO[a].isNotEmpty &&
          displayXO[a] == displayXO[b] &&
          displayXO[a] == displayXO[c]) {
        setState(() {
          String winner = displayXO[a] == 'O' ? 'You' : 'Robot';
          resultDeclaration = '$winner Win!';
          if (displayXO[a] == 'O') {
            oScore++; 
          } else { 
            xScore++;
          }
          // Guardar puntaje y limpiar el tablero guardado
          _saveGameData(); 
          _clearSavedBoard(); 
        });
        SoundService.playWinSound(); 
        return;
      }
    }

    if (!displayXO.contains('')) {
      setState(() {
        resultDeclaration = "It's a Draw!";
        // Guardar puntaje y limpiar el tablero guardado
        _saveGameData();
        _clearSavedBoard(); 
      });
      SoundService.playDrawSound();
    }
  }

  void _clearBoard() {
    setState(() {
      for (int i = 0; i < 9; i++) displayXO[i] = '';
      resultDeclaration = '';
      oTurn = true;
      _clearSavedBoard(); // ⬅️ Borrar estado guardado
    });
  }

  void _newGame() {
    _clearBoard();
    setState(() { 
      oScore = 0; 
      xScore = 0; 
      _saveGameData();
    });
  }

  void _changeDifficulty() async {
    final newDifficulty = await GameDialogs.showDifficultyDialog(context, currentDifficulty);
    if (newDifficulty != null) {
      setState(() { 
        currentDifficulty = newDifficulty; 
        _saveGameData(); 
      });
      _clearBoard();
    }
  }

  void _quitGame() async {
    final shouldQuit = await GameDialogs.showQuitDialog(context);
    if (shouldQuit) {
      if (Platform.isAndroid) SystemNavigator.pop(); else exit(0);
    }
  }
}