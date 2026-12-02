import 'dart:async';

/// Transforma erros técnicos em mensagens que o usuário entende.
String mensagemErro(Object e) {
  if (e is TimeoutException) {
    return 'Tempo esgotado. Verifique sua conexão e tente de novo.';
  }
  final s = e.toString();
  if (s.contains('SocketException') ||
      s.contains('ClientException') ||
      s.contains('Failed host lookup')) {
    return 'Sem conexão com a internet.';
  }
  return s.replaceFirst('Exception: ', '');
}
