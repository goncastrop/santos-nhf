import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device-side copy of the last data the app loaded, so it can open and show
/// the album, the saints and their prayers without network.
///
/// Uses the shared [LocalSnapshot] model, so the format is the same one the
/// server speaks; only the storage is local.
class LocalCache {
  static const _key = 'santos_nhf.snapshot.v1';

  /// Aparte de la foto de los datos: cerrar sesión borra el snapshot, pero
  /// la bienvenida ya la vio esta persona y no hay que volver a mostrarla.
  static const _welcomeKey = 'santos_nhf.welcome_seen.v1';

  /// Si ya se mostró la bienvenida en este dispositivo. Ante la duda dice
  /// que sí: mejor no mostrarla que mostrarla dos veces.
  Future<bool> welcomeSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_welcomeKey) ?? false;
    } catch (e) {
      debugPrint('LocalCache.welcomeSeen failed: $e');
      return true;
    }
  }

  static const _liveDismissedKey = 'santos_nhf.live_dismissed.v1';

  /// La trivia cuyo cartel se cerró en este dispositivo, así recargar la
  /// página no lo trae de vuelta.
  Future<int?> dismissedLiveGame() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_liveDismissedKey);
    } catch (e) {
      debugPrint('LocalCache.dismissedLiveGame failed: $e');
      return null;
    }
  }

  Future<void> markLiveGameDismissed(int? gameId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (gameId == null) {
        await prefs.remove(_liveDismissedKey);
      } else {
        await prefs.setInt(_liveDismissedKey, gameId);
      }
    } catch (e) {
      debugPrint('LocalCache.markLiveGameDismissed failed: $e');
    }
  }

  static const _albumCelebratedKey = 'santos_nhf.album_celebrated.v1';

  /// Con cuántos santos publicados se festejó el álbum completo de [user] en
  /// este dispositivo. Si el catálogo crece y lo vuelve a completar, hay
  /// festejo otra vez. Ante la duda dice que ya se festejó.
  Future<int?> albumCelebrated(String user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt('$_albumCelebratedKey.$user');
    } catch (e) {
      debugPrint('LocalCache.albumCelebrated failed: $e');
      return 1 << 30;
    }
  }

  Future<void> markAlbumCelebrated(String user, int total) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('$_albumCelebratedKey.$user', total);
    } catch (e) {
      debugPrint('LocalCache.markAlbumCelebrated failed: $e');
    }
  }

  static const _policySeenKey = 'santos_nhf.policy_seen.v1';

  /// La última versión de la política de privacidad cuyo aviso cerró [user]
  /// en este dispositivo. Ante la duda dice que ninguna: es mejor avisar dos
  /// veces que no avisar.
  Future<String?> policySeen(String user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('$_policySeenKey.$user');
    } catch (e) {
      debugPrint('LocalCache.policySeen failed: $e');
      return null;
    }
  }

  Future<void> markPolicySeen(String user, String version) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_policySeenKey.$user', version);
    } catch (e) {
      debugPrint('LocalCache.markPolicySeen failed: $e');
    }
  }

  Future<void> markWelcomeSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_welcomeKey, true);
    } catch (e) {
      debugPrint('LocalCache.markWelcomeSeen failed: $e');
    }
  }

  static const _notificationsAskedKey = 'santos_nhf.notifications_asked.v1';

  /// Si ya se pidió el permiso de notificaciones en este dispositivo, para
  /// pedirlo una sola vez por iniciativa propia. Ante la duda dice que sí.
  Future<bool> notificationsAsked() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_notificationsAskedKey) ?? false;
    } catch (e) {
      debugPrint('LocalCache.notificationsAsked failed: $e');
      return true;
    }
  }

  Future<void> markNotificationsAsked() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_notificationsAskedKey, true);
    } catch (e) {
      debugPrint('LocalCache.markNotificationsAsked failed: $e');
    }
  }

  Future<LocalSnapshot?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return null;
      return LocalSnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      // A corrupt or outdated snapshot is simply ignored.
      debugPrint('LocalCache.load failed: $e');
      return null;
    }
  }

  Future<void> save(LocalSnapshot snapshot) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(snapshot.toJson()));
    } catch (e) {
      debugPrint('LocalCache.save failed: $e');
    }
  }

  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (_) {}
  }
}
