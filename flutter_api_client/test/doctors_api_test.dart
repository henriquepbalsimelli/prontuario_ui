import 'package:test/test.dart';
import 'package:openapi/openapi.dart';


/// tests for DoctorsApi
void main() {
  final instance = Openapi().getDoctorsApi();

  group(DoctorsApi, () {
    // Create Doctor
    //
    //Future<DoctorResponse> createDoctorDoctorsPost(DoctorCreateRequest doctorCreateRequest) async
    test('test createDoctorDoctorsPost', () async {
      // TODO
    });

  });
}
