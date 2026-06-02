import 'package:test/test.dart';
import 'package:openapi/openapi.dart';


/// tests for PatientsApi
void main() {
  final instance = Openapi().getPatientsApi();

  group(PatientsApi, () {
    // Create Patient
    //
    //Future<PatientResponse> createPatientPatientsPost(PatientCreateRequest patientCreateRequest) async
    test('test createPatientPatientsPost', () async {
      // TODO
    });

    // Delete Patient
    //
    //Future deletePatientPatientsPatientIdDelete(String patientId) async
    test('test deletePatientPatientsPatientIdDelete', () async {
      // TODO
    });

    // Get Patient
    //
    //Future<PatientResponse> getPatientPatientsPatientIdGet(String patientId) async
    test('test getPatientPatientsPatientIdGet', () async {
      // TODO
    });

    // List Patients
    //
    //Future<BuiltList<PatientResponse>> listPatientsPatientsGet({ int page, int pageSize }) async
    test('test listPatientsPatientsGet', () async {
      // TODO
    });

    // Update Patient
    //
    //Future<PatientResponse> updatePatientPatientsPatientIdPut(String patientId, PatientUpdateRequest patientUpdateRequest) async
    test('test updatePatientPatientsPatientIdPut', () async {
      // TODO
    });

  });
}
