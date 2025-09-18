import 'package:flutter/services.dart';

class SoundService {

  // Sonido para el movimiento del jugador
  static Future<void> playPlayerMoveSound() async {
    try {
      await SystemSound.play(SystemSoundType.click);
      await HapticFeedback.lightImpact();
    } catch (e) {
      // Si falla, continuar sin sonido
    }
  }

  // Sonido para el movimiento del robot - usando múltiples clicks
  static Future<void> playRobotMoveSound() async {
    try {
      await SystemSound.play(SystemSoundType.alert);
      await HapticFeedback.mediumImpact();
    } catch (e) {
      // Si falla, continuar sin sonido
    }
  }

  // Sonido de victoria - secuencia de alerts
  static Future<void> playWinSound() async {
    try {
      await SystemSound.play(SystemSoundType.alert);
      await Future.delayed(const Duration(milliseconds: 200));
      await SystemSound.play(SystemSoundType.alert);
      await Future.delayed(const Duration(milliseconds: 200));
      await SystemSound.play(SystemSoundType.alert);
      await HapticFeedback.heavyImpact();
    } catch (e) {
      // Si falla, continuar sin sonido
    }
  }

  // Sonido de empate
  static Future<void> playDrawSound() async {
    try {
      await SystemSound.play(SystemSoundType.click);
      await Future.delayed(const Duration(milliseconds: 100));
      await SystemSound.play(SystemSoundType.click);
      await HapticFeedback.lightImpact();
    } catch (e) {
      // Si falla, continuar sin sonido
    }
  }

  // Métodos de compatibilidad
  static Future<void> playPlayerMoveWithHaptic() async {
    await playPlayerMoveSound();
  }

  static Future<void> playRobotMoveWithHaptic() async {
    await playRobotMoveSound();
  }
}