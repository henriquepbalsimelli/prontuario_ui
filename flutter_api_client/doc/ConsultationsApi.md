# openapi.api.ConsultationsApi

## Load the API package
```dart
import 'package:openapi/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createConsultationPatientsPatientIdConsultationsPost**](ConsultationsApi.md#createconsultationpatientspatientidconsultationspost) | **POST** /patients/{patient_id}/consultations | Create Consultation
[**listConsultationsPatientsPatientIdConsultationsGet**](ConsultationsApi.md#listconsultationspatientspatientidconsultationsget) | **GET** /patients/{patient_id}/consultations | List Consultations


# **createConsultationPatientsPatientIdConsultationsPost**
> ConsultationResponse createConsultationPatientsPatientIdConsultationsPost(patientId, consultationCreateRequest)

Create Consultation

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getConsultationsApi();
final String patientId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final ConsultationCreateRequest consultationCreateRequest = ; // ConsultationCreateRequest | 

try {
    final response = api.createConsultationPatientsPatientIdConsultationsPost(patientId, consultationCreateRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ConsultationsApi->createConsultationPatientsPatientIdConsultationsPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **patientId** | **String**|  | 
 **consultationCreateRequest** | [**ConsultationCreateRequest**](ConsultationCreateRequest.md)|  | 

### Return type

[**ConsultationResponse**](ConsultationResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listConsultationsPatientsPatientIdConsultationsGet**
> BuiltList<ConsultationResponse> listConsultationsPatientsPatientIdConsultationsGet(patientId, page, pageSize)

List Consultations

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getConsultationsApi();
final String patientId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final int page = 56; // int | 
final int pageSize = 56; // int | 

try {
    final response = api.listConsultationsPatientsPatientIdConsultationsGet(patientId, page, pageSize);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ConsultationsApi->listConsultationsPatientsPatientIdConsultationsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **patientId** | **String**|  | 
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 20]

### Return type

[**BuiltList&lt;ConsultationResponse&gt;**](ConsultationResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

