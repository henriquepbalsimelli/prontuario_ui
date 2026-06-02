import 'package:test/test.dart';
import 'package:openapi/openapi.dart';


/// tests for HealthApi
void main() {
  final instance = Openapi().getHealthApi();

  group(HealthApi, () {
    // Healthcheck
    //
    //Future<BuiltMap<String, String>> healthcheckHealthGet() async
    test('test healthcheckHealthGet', () async {
      // TODO
    });

  });
}
