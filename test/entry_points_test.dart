import 'package:forgottenlandapp_utils/datetime.dart';
import 'package:forgottenlandapp_utils/extensions.dart';
import 'package:forgottenlandapp_utils/server.dart';
import 'package:test/test.dart';

void main() {
  test('narrow entry points expose the same symbols as the barrel', () {
    final Map<String, dynamic> map = <String, dynamic>{'a': ' x ', 'b': null};
    // Map.clean() mutates in place; callers rely on that.
    map.clean();
    expect(map, <String, dynamic>{'a': 'x'});

    expect(DT.tibia.timeZone, 'Tibia');
    expect(EnvVar.databaseKey.name, 'databaseKey');
    expect(ApiResponse.success().statusCode, 200);
  });
}
