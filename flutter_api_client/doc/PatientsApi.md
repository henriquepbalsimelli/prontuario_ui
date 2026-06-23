# openapi.api.PatientsApi

## Load the API package
```dart
import 'package:openapi/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createPatientPatientsPost**](PatientsApi.md#createpatientpatientspost) | **POST** /patients | Create Patient
[**deletePatientPatientsPatientIdDelete**](PatientsApi.md#deletepatientpatientspatientiddelete) | **DELETE** /patients/{patient_id} | Delete Patient
[**getPatientPatientsPatientIdGet**](PatientsApi.md#getpatientpatientspatientidget) | **GET** /patients/{patient_id} | Get Patient
[**listPatientsPatientsGet**](PatientsApi.md#listpatientspatientsget) | **GET** /patients | List Patients
[**updatePatientPatientsPatientIdPut**](PatientsApi.md#updatepatientpatientspatientidput) | **PUT** /patients/{patient_id} | Update Patient


# **createPatientPatientsPost**
> PatientResponse createPatientPatientsPost(patientCreateRequest)

Create Patient

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getPatientsApi();
final PatientCreateRequest patientCreateRequest = ; // PatientCreateRequest | 

try {
    final response = api.createPatientPatientsPost(patientCreateRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PatientsApi->createPatientPatientsPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **patientCreateRequest** | [**PatientCreateRequest**](PatientCreateRequest.md)|  | 

### Return type

[**PatientResponse**](PatientResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deletePatientPatientsPatientIdDelete**
> deletePatientPatientsPatientIdDelete(patientId)

Delete Patient

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getPatientsApi();
final String patientId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.deletePatientPatientsPatientIdDelete(patientId);
} on DioException catch (e) {
    print('Exception when calling PatientsApi->deletePatientPatientsPatientIdDelete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **patientId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getPatientPatientsPatientIdGet**
> PatientResponse getPatientPatientsPatientIdGet(patientId)

Get Patient

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getPatientsApi();
final String patientId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.getPatientPatientsPatientIdGet(patientId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PatientsApi->getPatientPatientsPatientIdGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **patientId** | **String**|  | 

### Return type

[**PatientResponse**](PatientResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listPatientsPatientsGet**
> BuiltList<PatientResponse> listPatientsPatientsGet(page, pageSize, name)

List Patients

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getPatientsApi();
final int page = 56; // int | 
final int pageSize = 56; // int | 
final String name = name_example; // String | 

try {
    final response = api.listPatientsPatientsGet(page, pageSize, name);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PatientsApi->listPatientsPatientsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 20]
 **name** | **String**|  | [optional] 

### Return type

[**BuiltList&lt;PatientResponse&gt;**](PatientResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updatePatientPatientsPatientIdPut**
> PatientResponse updatePatientPatientsPatientIdPut(patientId, patientUpdateRequest)

Update Patient

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getPatientsApi();
final String patientId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final PatientUpdateRequest patientUpdateRequest = ; // PatientUpdateRequest | 

try {
    final response = api.updatePatientPatientsPatientIdPut(patientId, patientUpdateRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PatientsApi->updatePatientPatientsPatientIdPut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **patientId** | **String**|  | 
 **patientUpdateRequest** | [**PatientUpdateRequest**](PatientUpdateRequest.md)|  | 

### Return type

[**PatientResponse**](PatientResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

