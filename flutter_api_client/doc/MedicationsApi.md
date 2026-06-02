# openapi.api.MedicationsApi

## Load the API package
```dart
import 'package:openapi/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createMedicationMedicationsPost**](MedicationsApi.md#createmedicationmedicationspost) | **POST** /medications | Create Medication
[**listMedicationsMedicationsGet**](MedicationsApi.md#listmedicationsmedicationsget) | **GET** /medications | List Medications


# **createMedicationMedicationsPost**
> MedicationResponse createMedicationMedicationsPost(medicationCreateRequest)

Create Medication

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getMedicationsApi();
final MedicationCreateRequest medicationCreateRequest = ; // MedicationCreateRequest | 

try {
    final response = api.createMedicationMedicationsPost(medicationCreateRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MedicationsApi->createMedicationMedicationsPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **medicationCreateRequest** | [**MedicationCreateRequest**](MedicationCreateRequest.md)|  | 

### Return type

[**MedicationResponse**](MedicationResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMedicationsMedicationsGet**
> BuiltList<MedicationResponse> listMedicationsMedicationsGet(page, pageSize)

List Medications

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getMedicationsApi();
final int page = 56; // int | 
final int pageSize = 56; // int | 

try {
    final response = api.listMedicationsMedicationsGet(page, pageSize);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MedicationsApi->listMedicationsMedicationsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 20]

### Return type

[**BuiltList&lt;MedicationResponse&gt;**](MedicationResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

