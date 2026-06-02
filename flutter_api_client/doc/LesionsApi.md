# openapi.api.LesionsApi

## Load the API package
```dart
import 'package:openapi/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createLesionPatientsPatientIdLesionsPost**](LesionsApi.md#createlesionpatientspatientidlesionspost) | **POST** /patients/{patient_id}/lesions | Create Lesion
[**listPatientLesionsPatientsPatientIdLesionsGet**](LesionsApi.md#listpatientlesionspatientspatientidlesionsget) | **GET** /patients/{patient_id}/lesions | List Patient Lesions
[**updateLesionLesionsLesionIdPut**](LesionsApi.md#updatelesionlesionslesionidput) | **PUT** /lesions/{lesion_id} | Update Lesion


# **createLesionPatientsPatientIdLesionsPost**
> LesionResponse createLesionPatientsPatientIdLesionsPost(patientId, lesionCreateRequest)

Create Lesion

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getLesionsApi();
final String patientId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final LesionCreateRequest lesionCreateRequest = ; // LesionCreateRequest | 

try {
    final response = api.createLesionPatientsPatientIdLesionsPost(patientId, lesionCreateRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling LesionsApi->createLesionPatientsPatientIdLesionsPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **patientId** | **String**|  | 
 **lesionCreateRequest** | [**LesionCreateRequest**](LesionCreateRequest.md)|  | 

### Return type

[**LesionResponse**](LesionResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listPatientLesionsPatientsPatientIdLesionsGet**
> BuiltList<LesionResponse> listPatientLesionsPatientsPatientIdLesionsGet(patientId, page, pageSize)

List Patient Lesions

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getLesionsApi();
final String patientId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final int page = 56; // int | 
final int pageSize = 56; // int | 

try {
    final response = api.listPatientLesionsPatientsPatientIdLesionsGet(patientId, page, pageSize);
    print(response);
} on DioException catch (e) {
    print('Exception when calling LesionsApi->listPatientLesionsPatientsPatientIdLesionsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **patientId** | **String**|  | 
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 20]

### Return type

[**BuiltList&lt;LesionResponse&gt;**](LesionResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateLesionLesionsLesionIdPut**
> LesionResponse updateLesionLesionsLesionIdPut(lesionId, lesionUpdateRequest)

Update Lesion

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getLesionsApi();
final String lesionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final LesionUpdateRequest lesionUpdateRequest = ; // LesionUpdateRequest | 

try {
    final response = api.updateLesionLesionsLesionIdPut(lesionId, lesionUpdateRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling LesionsApi->updateLesionLesionsLesionIdPut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **lesionId** | **String**|  | 
 **lesionUpdateRequest** | [**LesionUpdateRequest**](LesionUpdateRequest.md)|  | 

### Return type

[**LesionResponse**](LesionResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

