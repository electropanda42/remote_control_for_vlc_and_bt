import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models.dart';

/// Сервис для управления Bluetooth на сервере с VLC.
/// IP-адрес берётся из объекта [Settings] — того же, что используется
/// для подключения к VLC. Это гарантирует, что кнопки всегда обращаются
/// по актуальному адресу, который пользователь видит в настройках.
class BluetoothControlService {
  final Settings settings;

  BluetoothControlService({required this.settings});

  /// Вызывает PHP-скрипт перезагрузки Bluetooth на сервере.
  /// Возвращает true, если сервер ответил успешно.
  Future<bool> restartBluetooth() async {
    return _callScript('/restart_BT/index.php');
  }

  /// Вызывает PHP-скрипт подключения Bluetooth-спикера.
  /// Возвращает true, если сервер ответил успешно.
  Future<bool> connectSpeaker() async {
    return _callScript('/connect_BT/index.php');
  }

  /// Общая логика вызова PHP-скрипта на сервере.
  Future<bool> _callScript(String path) async {
    try {
      final serverIp = settings.connection.ip;

      if (serverIp.isEmpty) {
        throw Exception(
          'IP-адрес сервера не задан. Укажите его в настройках VLC Connection.',
        );
      }

      final url = Uri.parse('http://$serverIp$path');
      final response = await http
          .get(url)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['status'] == 'success';
      }
      return false;
    } catch (e) {
      print('Ошибка при вызове $path: $e');
      return false;
    }
  }
}