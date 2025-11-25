import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

// 🛑 IMPORTANTE: Asegúrate de que las rutas de los archivos .mp3
// coincidan exactamente con la estructura de tu carpeta 'assets/sounds/'
// y tu pubspec.yaml.

class SoundService {
  // Jugadores estáticos de audio que se inicializan una vez.
  static final AudioPlayer _player = AudioPlayer();
  static final AudioPlayer _robotPlayer = AudioPlayer(); 
  static final AudioPlayer _winPlayer = AudioPlayer();
  static final AudioPlayer _drawPlayer = AudioPlayer();

  // El SoundService solo necesita ser inicializado si necesitas precargar. 
  // Con 'audioplayers', Source.asset permite reproducir directamente.

  // --- 1. Movimiento del Jugador O ---
  static void playPlayerMoveWithHaptic() async {
    // Reproduce el sonido
    await _player.play(AssetSource('sounds/player_move.mp3'), volume: 0.5);
    
    // Agrega feedback háptico (vibración corta)
    HapticFeedback.lightImpact();
  }

  static void playRobotMoveWithHaptic() async {
    await _robotPlayer.play(AssetSource('sounds/robot_move.wav'), volume: 0.5);
    
    HapticFeedback.lightImpact();
  }

  static void playWinSound() async {
    await _player.stop(); 
    await _robotPlayer.stop(); 
    await _winPlayer.play(AssetSource('sounds/win.ogg'), volume: 1.0);
  }

  // --- 4. Empate ---
  static void playDrawSound() async {
    await _drawPlayer.play(AssetSource('sounds/lose.wav'), volume: 0.8);
  }
}