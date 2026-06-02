import 'package:test/test.dart';
import 'package:openapi/openapi.dart';


/// tests for LesionsApi
void main() {
  final instance = Openapi().getLesionsApi();

  group(LesionsApi, () {
    // Create Lesion
    //
    //Future<LesionResponse> createLesionPatientsPatientIdLesionsPost(String patientId, LesionCreateRequest lesionCreateRequest) async
    test('test createLesionPatientsPatientIdLesionsPost', () async {
      // TODO
    });

    // List Patient Lesions
    //
    //Future<BuiltList<LesionResponse>> listPatientLesionsPatientsPatientIdLesionsGet(String patientId, { int page, int pageSize }) async
    test('test listPatientLesionsPatientsPatientIdLesionsGet', () async {
      // TODO
    });

    // Update Lesion
    //
    //Future<LesionResponse> updateLesionLesionsLesionIdPut(String lesionId, LesionUpdateRequest lesionUpdateRequest) async
    test('test updateLesionLesionsLesionIdPut', () async {
      // TODO
    });

  });
}
