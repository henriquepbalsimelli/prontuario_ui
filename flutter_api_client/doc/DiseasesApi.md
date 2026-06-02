# openapi.api.DiseasesApi

## Load the API package
```dart
import 'package:openapi/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createDiseaseDiseasesPost**](DiseasesApi.md#creatediseasediseasespost) | **POST** /diseases | Create Disease
[**listDiseasesDiseasesGet**](DiseasesApi.md#listdiseasesdiseasesget) | **GET** /diseases | List Diseases


# **createDiseaseDiseasesPost**
> DiseaseResponse createDiseaseDiseasesPost(diseaseCreateRequest)

Create Disease

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getDiseasesApi();
final DiseaseCreateRequest diseaseCreateRequest = ; // DiseaseCreateRequest | 

try {
    final response = api.createDiseaseDiseasesPost(diseaseCreateRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling DiseasesApi->createDiseaseDiseasesPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **diseaseCreateRequest** | [**DiseaseCreateRequest**](DiseaseCreateRequest.md)|  | 

### Return type

[**DiseaseResponse**](DiseaseResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDiseasesDiseasesGet**
> BuiltList<DiseaseResponse> listDiseasesDiseasesGet(page, pageSize)

List Diseases

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getDiseasesApi();
final int page = 56; // int | 
final int pageSize = 56; // int | 

try {
    final response = api.listDiseasesDiseasesGet(page, pageSize);
    print(response);
} on DioException catch (e) {
    print('Exception when calling DiseasesApi->listDiseasesDiseasesGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 20]

### Return type

[**BuiltList&lt;DiseaseResponse&gt;**](DiseaseResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

