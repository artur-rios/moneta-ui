// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_customers_client.dart';

// dart format off

// **************************************************************************
// RetrofitGenerator
// **************************************************************************

// ignore_for_file: type=lint
// ignore_for_file: unnecessary_brace_in_string_interps,no_leading_underscores_for_local_identifiers,unused_element,unnecessary_string_interpolations,unused_element_parameter,avoid_unused_constructor_parameters,unreachable_from_main,avoid_redundant_argument_values

class _SellerCustomersClient extends SellerCustomersClient {
  _SellerCustomersClient._(
    this._dio,
    Dio _transport, {
    this.baseUrl,
    this.errorLogger,
  }) : super._(_transport);

  final Dio _dio;

  String? baseUrl;

  final ParseErrorLogger? errorLogger;

  @override
  Future<SellerCustomerViewIReadOnlyListDataOutput$Response>
  sellerCustomersSearch({
    Map<String, Object?> extra = const {
      "openapi.security": [
        {"UiToken": []},
      ],
      "openapi.securitySchemes": {
        "UiToken": {
          "type": "http",
          "scheme": "bearer",
          "description": "Heimdall's token, or a customer session's, on the UI API (/api/ outside /api/v1/) only.",
        },
      },
    },
    CancelToken? cancelToken,
    Options? options,
    required String sellerId,
    String? search,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{r'search': search};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options =
        _setStreamType<SellerCustomerViewIReadOnlyListDataOutput$Response>(
          Options(method: 'GET', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/sellers/${_pathSegment(sellerId)}/customers',
                queryParameters: queryParameters,
                data: _data,
                cancelToken: cancelToken,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late SellerCustomerViewIReadOnlyListDataOutput$Response _value;
    try {
      _value = SellerCustomerViewIReadOnlyListDataOutput$Response.fromJson(
        _result.data!,
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<SellerCustomerDetailViewDataOutput$Response> sellerCustomersGet({
    Map<String, Object?> extra = const {
      "openapi.security": [
        {"UiToken": []},
      ],
      "openapi.securitySchemes": {
        "UiToken": {
          "type": "http",
          "scheme": "bearer",
          "description": "Heimdall's token, or a customer session's, on the UI API (/api/ outside /api/v1/) only.",
        },
      },
    },
    CancelToken? cancelToken,
    Options? options,
    required String sellerId,
    required String id,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options =
        _setStreamType<SellerCustomerDetailViewDataOutput$Response>(
          Options(method: 'GET', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/sellers/${_pathSegment(sellerId)}/customers/${_pathSegment(id)}',
                queryParameters: queryParameters,
                data: _data,
                cancelToken: cancelToken,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late SellerCustomerDetailViewDataOutput$Response _value;
    try {
      _value = SellerCustomerDetailViewDataOutput$Response.fromJson(
        _result.data!,
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<CustomerExport> sellerCustomersExport({
    Map<String, Object?> extra = const {
      "openapi.security": [
        {"UiToken": []},
      ],
      "openapi.securitySchemes": {
        "UiToken": {
          "type": "http",
          "scheme": "bearer",
          "description": "Heimdall's token, or a customer session's, on the UI API (/api/ outside /api/v1/) only.",
        },
      },
    },
    CancelToken? cancelToken,
    Options? options,
    required String sellerId,
    required String id,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<CustomerExport>(
      Options(method: 'GET', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/api/sellers/${_pathSegment(sellerId)}/customers/${_pathSegment(id)}/export',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late CustomerExport _value;
    try {
      _value = CustomerExport.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<SellerCustomerViewDataOutput$Response> sellerCustomersErase({
    Map<String, Object?> extra = const {
      "openapi.security": [
        {"UiToken": []},
      ],
      "openapi.securitySchemes": {
        "UiToken": {
          "type": "http",
          "scheme": "bearer",
          "description": "Heimdall's token, or a customer session's, on the UI API (/api/ outside /api/v1/) only.",
        },
      },
    },
    CancelToken? cancelToken,
    Options? options,
    required String sellerId,
    required String id,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<SellerCustomerViewDataOutput$Response>(
      Options(method: 'POST', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/api/sellers/${_pathSegment(sellerId)}/customers/${_pathSegment(id)}/erase',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late SellerCustomerViewDataOutput$Response _value;
    try {
      _value = SellerCustomerViewDataOutput$Response.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  RequestOptions _setStreamType<T>(RequestOptions requestOptions) {
    if (T != dynamic &&
        !(requestOptions.responseType == ResponseType.bytes ||
            requestOptions.responseType == ResponseType.stream)) {
      if (T == String) {
        requestOptions.responseType = ResponseType.plain;
      } else {
        requestOptions.responseType = ResponseType.json;
      }
    }
    return requestOptions;
  }

  String _combineBaseUrls(String dioBaseUrl, String? baseUrl) {
    if (baseUrl == null || baseUrl.trim().isEmpty) {
      return dioBaseUrl;
    }

    final url = Uri.parse(baseUrl);

    if (url.isAbsolute) {
      return url.toString();
    }

    return Uri.parse(dioBaseUrl).resolveUri(url).toString();
  }
}

// dart format on

/// A path parameter as one percent-encoded segment.
///
/// Added by tool/generate_api_client.dart. `.`, `..` and the empty string
/// cannot be one segment of a URI at all, since the URI would drop or climb a
/// segment, so they are refused before anything is sent.
String _pathSegment(String value) {
  if (value.isEmpty || value == '.' || value == '..') {
    throw ArgumentError.value(value, 'value', 'is not a path segment');
  }

  return Uri.encodeComponent(value);
}
