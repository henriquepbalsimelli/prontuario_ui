import 'package:test/test.dart';
import 'package:openapi/openapi.dart';


/// tests for DiseasesApi
void main() {
  final instance = Openapi().getDiseasesApi();

  group(DiseasesApi, () {
    // Create Disease
    //
    //Future<DiseaseResponse> createDiseaseDiseasesPost(DiseaseCreateRequest diseaseCreateRequest) async
    test('test createDiseaseDiseasesPost', () async {
      // TODO
    });

    // List Diseases
    //
    //Future<BuiltList<DiseaseResponse>> listDiseasesDiseasesGet({ int page, int pageSize }) async
    test('test listDiseasesDiseasesGet', () async {
      // TODO
    });

  });
}
