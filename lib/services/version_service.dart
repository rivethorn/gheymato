import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '/settings.dart';

class VersionService {
  static const String _apiUrl = 'https://curapi.vercel.app/api/version';

  Future<bool> isUpdateForce() async {
    // Assign a NEW AppSettings instance (not mutate in place) so the
    // ValueNotifier fires and listening widgets rebuild.
    settingsNotifier.value = settingsNotifier.value.copyWith(isLoading: true);

    try {
      final response = await http.get(Uri.parse(_apiUrl));

      if (response.statusCode == 200) {
        settingsNotifier.value = settingsNotifier.value.copyWith(
          isLoading: false,
        );

        return json.decode(response.body);
      } else {
        throw Exception("not 200 res");
      }
    } catch (e) {
      // Never leave the app stuck on the spinner if the request fails.
      settingsNotifier.value = settingsNotifier.value.copyWith(
        isLoading: false,
      );
      // Surface connectivity problems (no internet, DNS failure, ...) as a
      // distinct exception so the UI can show a specific "no internet"
      // message instead of a generic error.
      if (e is SocketException || e is http.ClientException) {
        // throw NoInternetException();
      }
      throw Exception(e.toString());
    }
  }
}

class EnableService {
  static const String _apiUrl = 'https://curapi.vercel.app/api/enabled';

  Future<bool> isAppEnable() async {
    // Assign a NEW AppSettings instance (not mutate in place) so the
    // ValueNotifier fires and listening widgets rebuild.
    settingsNotifier.value = settingsNotifier.value.copyWith(isLoading: true);

    try {
      final response = await http.get(Uri.parse(_apiUrl));

      if (response.statusCode == 200) {
        settingsNotifier.value = settingsNotifier.value.copyWith(
          isLoading: false,
        );

        return json.decode(response.body);
      } else {
        throw Exception("not 200 res");
      }
    } catch (e) {
      // Never leave the app stuck on the spinner if the request fails.
      settingsNotifier.value = settingsNotifier.value.copyWith(
        isLoading: false,
      );
      // Surface connectivity problems (no internet, DNS failure, ...) as a
      // distinct exception so the UI can show a specific "no internet"
      // message instead of a generic error.
      if (e is SocketException || e is http.ClientException) {
        // throw NoInternetException();
      }
      return false;
    }
  }
}
