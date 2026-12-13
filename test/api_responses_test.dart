import 'dart:convert';

import 'package:forgottenlandapp_utils/utils.dart';
import 'package:test/test.dart';

void main() {
  group('ApiResponse.success with non-finite doubles', () {
    test('NaN and infinities become strings instead of throwing', () async {
      final ApiResponse response = ApiResponse.success(
        data: <String, dynamic>{
          'nan': double.nan,
          'inf': double.infinity,
          'negInf': double.negativeInfinity,
          'nested': <dynamic>[1.5, double.nan],
          'finite': 1.5,
          'int': 42,
        },
      );

      final Map<String, dynamic> body =
          jsonDecode(await response.readAsString()) as Map<String, dynamic>;
      final Map<String, dynamic> data = body['data'] as Map<String, dynamic>;

      expect(data['nan'], 'NaN');
      expect(data['inf'], 'Infinity');
      expect(data['negInf'], '-Infinity');
      expect(data['nested'], <dynamic>[1.5, 'NaN']);
      expect(data['finite'], 1.5);
      expect(data['int'], 42);
    });

    test('a bare non-finite double as data does not throw', () async {
      final ApiResponse response = ApiResponse.success(data: double.nan);

      final Map<String, dynamic> body =
          jsonDecode(await response.readAsString()) as Map<String, dynamic>;

      expect(body['data'], 'NaN');
    });
  });
}
