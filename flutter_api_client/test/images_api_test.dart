import 'package:test/test.dart';
import 'package:openapi/openapi.dart';


/// tests for ImagesApi
void main() {
  final instance = Openapi().getImagesApi();

  group(ImagesApi, () {
    // Confirm Image Upload
    //
    //Future<ImageConfirmUploadResponse> confirmImageUploadImagesImageIdConfirmUploadPost(String imageId) async
    test('test confirmImageUploadImagesImageIdConfirmUploadPost', () async {
      // TODO
    });

    // Create Presigned Url
    //
    //Future<ImagePresignedUrlResponse> createPresignedUrlImagesPresignedUrlPost(ImagePresignedUrlRequest imagePresignedUrlRequest) async
    test('test createPresignedUrlImagesPresignedUrlPost', () async {
      // TODO
    });

    // List Patient Images
    //
    //Future<BuiltList<ImageResponse>> listPatientImagesPatientsPatientIdImagesGet(String patientId, { int page, int pageSize }) async
    test('test listPatientImagesPatientsPatientIdImagesGet', () async {
      // TODO
    });

  });
}
