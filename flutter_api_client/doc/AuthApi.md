# openapi.api.AuthApi

## Load the API package
```dart
import 'package:openapi/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**loginAuthLoginPost**](AuthApi.md#loginauthloginpost) | **POST** /auth/login | Login


# **loginAuthLoginPost**
> AuthTokenResponse loginAuthLoginPost(authLoginRequest)

Login

### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getAuthApi();
final AuthLoginRequest authLoginRequest = ; // AuthLoginRequest | 

try {
    final response = api.loginAuthLoginPost(authLoginRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->loginAuthLoginPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **authLoginRequest** | [**AuthLoginRequest**](AuthLoginRequest.md)|  | 

### Return type

[**AuthTokenResponse**](AuthTokenResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

