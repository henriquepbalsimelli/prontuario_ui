import 'package:test/test.dart';
import 'package:openapi/openapi.dart';


/// tests for MedicationsApi
void main() {
  final instance = Openapi().getMedicationsApi();

  group(MedicationsApi, () {
    // Create Medication
    //
    //Future<MedicationResponse> createMedicationMedicationsPost(MedicationCreateRequest medicationCreateRequest) async
    test('test createMedicationMedicationsPost', () async {
      // TODO
    });

    // List Medications
    //
    //Future<BuiltList<MedicationResponse>> listMedicationsMedicationsGet({ int page, int pageSize }) async
    test('test listMedicationsMedicationsGet', () async {
      // TODO
    });

  });
}
