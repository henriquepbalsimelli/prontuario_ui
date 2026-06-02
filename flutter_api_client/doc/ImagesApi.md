# openapi.api.ImagesApi

## Load the API package
```dart
import 'package:openapi/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**confirmImageUploadImagesImageIdConfirmUploadPost**](ImagesApi.md#confirmimageuploadimagesimageidconfirmuploadpost) | **POST** /images/{image_id}/confirm-upload | Confirm Image Upload
[**createPresignedUrlImagesPresignedUrlPost**](ImagesApi.md#createpresignedurlimagespresignedurlpost) | **POST** /images/presigned-url | Create Presigned Url
[**listPatientImagesPatientsPatientIdImagesGet**](ImagesApi.md#listpatientimagespatientspatientidimagesget) | **GET** /patients/{patient_id}/images | List Patient Images


# **confirmImageUploadImagesImageIdConfirmUploadPost**
> ImageConfirmUploadResponse confirmImageUploadImagesImageIdConfirmUploadPost(imageId)

Confirm Image Upload

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getImagesApi();
final String imageId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.confirmImageUploadImagesImageIdConfirmUploadPost(imageId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ImagesApi->confirmImageUploadImagesImageIdConfirmUploadPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **imageId** | **String**|  | 

### Return type

[**ImageConfirmUploadResponse**](ImageConfirmUploadResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createPresignedUrlImagesPresignedUrlPost**
> ImagePresignedUrlResponse createPresignedUrlImagesPresignedUrlPost(imagePresignedUrlRequest)

Create Presigned Url

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getImagesApi();
final ImagePresignedUrlRequest imagePresignedUrlRequest = ; // ImagePresignedUrlRequest | 

try {
    final response = api.createPresignedUrlImagesPresignedUrlPost(imagePresignedUrlRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ImagesApi->createPresignedUrlImagesPresignedUrlPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **imagePresignedUrlRequest** | [**ImagePresignedUrlRequest**](ImagePresignedUrlRequest.md)|  | 

### Return type

[**ImagePresignedUrlResponse**](ImagePresignedUrlResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listPatientImagesPatientsPatientIdImagesGet**
> BuiltList<ImageResponse> listPatientImagesPatientsPatientIdImagesGet(patientId, page, pageSize)

List Patient Images

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getImagesApi();
final String patientId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final int page = 56; // int | 
final int pageSize = 56; // int | 

try {
    final response = api.listPatientImagesPatientsPatientIdImagesGet(patientId, page, pageSize);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ImagesApi->listPatientImagesPatientsPatientIdImagesGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **patientId** | **String**|  | 
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 20]

### Return type

[**BuiltList&lt;ImageResponse&gt;**](ImageResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

