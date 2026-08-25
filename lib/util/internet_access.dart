import 'dart:io';

Future<bool> hasInternet() async {
  try {
    final result = await InternetAddress.lookup('myket.ir');
    return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
  } on SocketException {
    return false;
  }
}
