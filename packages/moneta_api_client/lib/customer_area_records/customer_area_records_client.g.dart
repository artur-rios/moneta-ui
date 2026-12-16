// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_area_records_client.dart';

// dart format off

// **************************************************************************
// RetrofitGenerator
// **************************************************************************

// ignore_for_file: type=lint
// ignore_for_file: unnecessary_brace_in_string_interps,no_leading_underscores_for_local_identifiers,unused_element,unnecessary_string_interpolations,unused_element_parameter,avoid_unused_constructor_parameters,unreachable_from_main,avoid_redundant_argument_values

class _CustomerAreaRecordsClient extends CustomerAreaRecordsClient {
  _CustomerAreaRecordsClient._(
    this._dio,
    Dio _transport, {
    this.baseUrl,
    this.errorLogger,
  }) : super._(_transport);

  final Dio _dio;

  String? baseUrl;

  final ParseErrorLogger? errorLogger;

  @override
  Future<CustomerSubscriptionViewIReadOnlyListDataOutput$Response>
  customerAreaRecordsSubscriptions({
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
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options =
        _setStreamType<
          CustomerSubscriptionViewIReadOnlyListDataOutput$Response
        >(
          Options(method: 'GET', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/customer-area/subscriptions',
                queryParameters: queryParameters,
                data: _data,
                cancelToken: cancelToken,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late CustomerSubscriptionViewIReadOnlyListDataOutput$Response _value;
    try {
      _value =
          CustomerSubscriptionViewIReadOnlyListDataOutput$Response.fromJson(
            _result.data!,
          );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<CustomerBillViewIReadOnlyListDataOutput$Response>
  customerAreaRecordsBills({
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
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options =
        _setStreamType<CustomerBillViewIReadOnlyListDataOutput$Response>(
          Options(method: 'GET', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/customer-area/bills',
                queryParameters: queryParameters,
                data: _data,
                cancelToken: cancelToken,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late CustomerBillViewIReadOnlyListDataOutput$Response _value;
    try {
      _value = CustomerBillViewIReadOnlyListDataOutput$Response.fromJson(
        _result.data!,
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<CustomerReceiptViewDataOutput$Response> customerAreaRecordsReceipt({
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
    required String id,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<CustomerReceiptViewDataOutput$Response>(
      Options(method: 'GET', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/api/customer-area/receipts/${_pathSegment(id)}',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late CustomerReceiptViewDataOutput$Response _value;
    try {
      _value = CustomerReceiptViewDataOutput$Response.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<RefundCommandOutputDataOutput$Response> customerAreaRecordsRefund({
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
    required String id,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<RefundCommandOutputDataOutput$Response>(
      Options(method: 'POST', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/api/customer-area/payments/${_pathSegment(id)}/refund',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late RefundCommandOutputDataOutput$Response _value;
    try {
      _value = RefundCommandOutputDataOutput$Response.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<CustomerPriceOptionIReadOnlyListDataOutput$Response>
  customerAreaRecordsPrices({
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
        _setStreamType<CustomerPriceOptionIReadOnlyListDataOutput$Response>(
          Options(method: 'GET', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/customer-area/subscriptions/${_pathSegment(id)}/prices',
                queryParameters: queryParameters,
                data: _data,
                cancelToken: cancelToken,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late CustomerPriceOptionIReadOnlyListDataOutput$Response _value;
    try {
      _value = CustomerPriceOptionIReadOnlyListDataOutput$Response.fromJson(
        _result.data!,
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<SubscriptionChangeCommandOutputDataOutput$Response>
  customerAreaRecordsChange({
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
    required String id,
    required ChangeCustomerSubscriptionCommand body,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{
      r'Accept': 'application/json',
      r'Content-Type': 'application/json',
    };
    _headers.removeWhere((k, v) => v == null);
    final _data = <String, dynamic>{};
    _data.addAll(body.toJson());
    final _options =
        _setStreamType<SubscriptionChangeCommandOutputDataOutput$Response>(
          Options(
                method: 'POST',
                headers: _headers,
                extra: _extra,
                contentType: 'application/json',
              )
              .compose(
                _dio.options,
                '/api/customer-area/subscriptions/${_pathSegment(id)}/change',
                queryParameters: queryParameters,
                data: _data,
                cancelToken: cancelToken,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late SubscriptionChangeCommandOutputDataOutput$Response _value;
    try {
      _value = SubscriptionChangeCommandOutputDataOutput$Response.fromJson(
        _result.data!,
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<SubscriptionChangeCommandOutputDataOutput$Response>
  customerAreaRecordsUncancel({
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
        _setStreamType<SubscriptionChangeCommandOutputDataOutput$Response>(
          Options(method: 'POST', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/customer-area/subscriptions/${_pathSegment(id)}/uncancel',
                queryParameters: queryParameters,
                data: _data,
                cancelToken: cancelToken,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late SubscriptionChangeCommandOutputDataOutput$Response _value;
    try {
      _value = SubscriptionChangeCommandOutputDataOutput$Response.fromJson(
        _result.data!,
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<BillPageCommandOutputDataOutput$Response> customerAreaRecordsPayBill({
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
    required String id,
    required PayCustomerBillCommand body,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{
      r'Accept': 'application/json',
      r'Content-Type': 'application/json',
    };
    _headers.removeWhere((k, v) => v == null);
    final _data = <String, dynamic>{};
    _data.addAll(body.toJson());
    final _options = _setStreamType<BillPageCommandOutputDataOutput$Response>(
      Options(
            method: 'POST',
            headers: _headers,
            extra: _extra,
            contentType: 'application/json',
          )
          .compose(
            _dio.options,
            '/api/customer-area/bills/${_pathSegment(id)}/payments',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late BillPageCommandOutputDataOutput$Response _value;
    try {
      _value = BillPageCommandOutputDataOutput$Response.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<CustomerDetailsViewDataOutput$Response> customerAreaRecordsDetails({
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
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<CustomerDetailsViewDataOutput$Response>(
      Options(method: 'GET', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/api/customer-area/details',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late CustomerDetailsViewDataOutput$Response _value;
    try {
      _value = CustomerDetailsViewDataOutput$Response.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<CustomerDetailsViewDataOutput$Response>
  customerAreaRecordsSaveDetails({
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
    required UpdateCustomerDetailsCommand body,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{
      r'Accept': 'application/json',
      r'Content-Type': 'application/json',
    };
    _headers.removeWhere((k, v) => v == null);
    final _data = <String, dynamic>{};
    _data.addAll(body.toJson());
    final _options = _setStreamType<CustomerDetailsViewDataOutput$Response>(
      Options(
            method: 'PUT',
            headers: _headers,
            extra: _extra,
            contentType: 'application/json',
          )
          .compose(
            _dio.options,
            '/api/customer-area/details',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late CustomerDetailsViewDataOutput$Response _value;
    try {
      _value = CustomerDetailsViewDataOutput$Response.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<ObjectDataOutput$Response> customerAreaRecordsEndSession({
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
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<ObjectDataOutput$Response>(
      Options(method: 'DELETE', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/api/customer-area/session',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late ObjectDataOutput$Response _value;
    try {
      _value = ObjectDataOutput$Response.fromJson(_result.data!);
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
