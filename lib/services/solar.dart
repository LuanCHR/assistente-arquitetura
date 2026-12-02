import 'dart:math';

/// Cálculos solares simples (aproximação suficiente para estudo preliminar).

int diaDoAno(DateTime d) =>
    d.difference(DateTime(d.year, 1, 1)).inDays + 1;

/// Declinação solar em graus.
double declinacaoSolar(DateTime d) {
  final n = diaDoAno(d);
  return 23.44 * sin(2 * pi * (284 + n) / 365);
}

double _rad(double g) => g * pi / 180;
double _deg(double r) => r * 180 / pi;

/// Azimute do nascer do sol (graus a partir do Norte, sentido horário).
double azimuteNascer(double latitude, DateTime d) {
  final dec = _rad(declinacaoSolar(d));
  final c = (sin(dec) / cos(_rad(latitude))).clamp(-1.0, 1.0);
  return _deg(acos(c));
}

/// Azimute do pôr do sol.
double azimutePor(double latitude, DateTime d) =>
    360 - azimuteNascer(latitude, d);

/// Altura do sol ao meio-dia solar, em graus acima do horizonte.
double alturaMeioDia(double latitude, DateTime d) =>
    90 - (latitude - declinacaoSolar(d)).abs();

const _pontos = ['N', 'NE', 'L', 'SE', 'S', 'SO', 'O', 'NO'];

/// Converte graus em ponto cardeal/colateral (N, NE, L, SE, S, SO, O, NO).
String pontoCardeal(double graus) {
  final g = ((graus % 360) + 360) % 360;
  return _pontos[((g + 22.5) % 360) ~/ 45];
}
