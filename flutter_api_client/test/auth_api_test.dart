import 'package:test/test.dart';
import 'package:openapi/openapi.dart';


/// tests for AuthApi
void main() {
  final instance = Openapi().getAuthApi();

  group(AuthApi, () {
    // Login
    //
    //Future<AuthTokenResponse> loginAuthLoginPost(AuthLoginRequest authLoginRequest) async
    test('test loginAuthLoginPost', () async {
      // TODO
    });

  });
}
