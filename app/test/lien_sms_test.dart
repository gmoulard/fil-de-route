import 'package:flutter_test/flutter_test.dart';
import 'package:fil_de_route/config.dart';
import 'package:fil_de_route/screens/home.dart';

void main() {
  test('les liens des SMS mènent à app.nautilink.org (NL-D-237)', () {
    expect(kWebUrl, 'https://app.nautilink.org/nautilink');
    expect(
      voyagePageUrl('n1'),
      'https://app.nautilink.org/nautilink/navigations/n1',
    );
  });
}
