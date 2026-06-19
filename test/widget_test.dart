import 'package:flutter_test/flutter_test.dart';
import 'package:roomrise/main.dart';
void main() {
  testWidgets("smoke test", (t) async {
    await t.pumpWidget(const RoomRiseApp());
  });
}
