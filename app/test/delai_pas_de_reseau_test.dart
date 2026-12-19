import 'package:flutter_test/flutter_test.dart';
import 'package:roadlink/screens/navigation_reel.dart';

// RG-SOR-02, D-39 : menu du délai « Pas de réseau ».
void main() {
  test('libellés du délai « Pas de réseau »', () {
    expect(dureeDelai(15), '15 min');
    expect(dureeDelai(60), '1 h');
    expect(dureeDelai(75), '1 h 15');
    expect(dureeDelai(720), '12 h');
  });
}
