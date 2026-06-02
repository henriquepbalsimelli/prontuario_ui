import 'package:test/test.dart';
import 'package:openapi/openapi.dart';


/// tests for ConsultationsApi
void main() {
  final instance = Openapi().getConsultationsApi();

  group(ConsultationsApi, () {
    // Create Consultation
    //
    //Future<ConsultationResponse> createConsultationPatientsPatientIdConsultationsPost(String patientId, ConsultationCreateRequest consultationCreateRequest) async
    test('test createConsultationPatientsPatientIdConsultationsPost', () async {
      // TODO
    });

    // List Consultations
    //
    //Future<BuiltList<ConsultationResponse>> listConsultationsPatientsPatientIdConsultationsGet(String patientId, { int page, int pageSize }) async
    test('test listConsultationsPatientsPatientIdConsultationsGet', () async {
      // TODO
    });

  });
}
