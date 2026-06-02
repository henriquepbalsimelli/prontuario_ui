# openapi.api.DoctorsApi

## Load the API package
```dart
import 'package:openapi/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createDoctorDoctorsPost**](DoctorsApi.md#createdoctordoctorspost) | **POST** /doctors | Create Doctor
[**updateDoctorPreferencesDoctorsDoctorIdPreferencesPut**](DoctorsApi.md#updatedoctorpreferencesdoctorsdoctoridpreferencesput) | **PUT** /doctors/{doctor_id}/preferences | Update Doctor Preferences


# **createDoctorDoctorsPost**
> DoctorResponse createDoctorDoctorsPost(doctorCreateRequest)

Create Doctor

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getDoctorsApi();
final DoctorCreateRequest doctorCreateRequest = ; // DoctorCreateRequest | 

try {
    final response = api.createDoctorDoctorsPost(doctorCreateRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling DoctorsApi->createDoctorDoctorsPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **doctorCreateRequest** | [**DoctorCreateRequest**](DoctorCreateRequest.md)|  | 

### Return type

[**DoctorResponse**](DoctorResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDoctorPreferencesDoctorsDoctorIdPreferencesPut**
> DoctorPreferencesResponse updateDoctorPreferencesDoctorsDoctorIdPreferencesPut(doctorId, doctorPreferencesRequest)

Update Doctor Preferences

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getDoctorsApi();
final String doctorId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final DoctorPreferencesRequest doctorPreferencesRequest = ; // DoctorPreferencesRequest | 

try {
    final response = api.updateDoctorPreferencesDoctorsDoctorIdPreferencesPut(doctorId, doctorPreferencesRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling DoctorsApi->updateDoctorPreferencesDoctorsDoctorIdPreferencesPut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **doctorId** | **String**|  | 
 **doctorPreferencesRequest** | [**DoctorPreferencesRequest**](DoctorPreferencesRequest.md)|  | 

### Return type

[**DoctorPreferencesResponse**](DoctorPreferencesResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

