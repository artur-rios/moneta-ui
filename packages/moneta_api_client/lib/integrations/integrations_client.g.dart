// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'integrations_client.dart';

// dart format off

// **************************************************************************
// RetrofitGenerator
// **************************************************************************

// ignore_for_file: type=lint
// ignore_for_file: unnecessary_brace_in_string_interps,no_leading_underscores_for_local_identifiers,unused_element,unnecessary_string_interpolations,unused_element_parameter,avoid_unused_constructor_parameters,unreachable_from_main,avoid_redundant_argument_values

class _IntegrationsClient extends IntegrationsClient {
  _IntegrationsClient._(
    this._dio,
    Dio _transport, {
    this.baseUrl,
    this.errorLogger,
  }) : super._(_transport);

  final Dio _dio;

  String? baseUrl;

  final ParseErrorLogger? errorLogger;

  @override
  Future<IntegrationsQueryOutputDataOutput$Response> integrationsList({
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
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<IntegrationsQueryOutputDataOutput$Response>(
      Options(method: 'GET', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/api/sellers/${_pathSegment(sellerId)}/integrations',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late IntegrationsQueryOutputDataOutput$Response _value;
    try {
      _value = IntegrationsQueryOutputDataOutput$Response.fromJson(
        _result.data!,
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<IntegrationCommandOutputDataOutput$Response> integrationsCreate({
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
    required CreateIntegrationCommand body,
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
        _setStreamType<IntegrationCommandOutputDataOutput$Response>(
          Options(
                method: 'POST',
                headers: _headers,
                extra: _extra,
                contentType: 'application/json',
              )
              .compose(
                _dio.options,
                '/api/sellers/${_pathSegment(sellerId)}/integrations',
                queryParameters: queryParameters,
                data: _data,
                cancelToken: cancelToken,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late IntegrationCommandOutputDataOutput$Response _value;
    try {
      _value = IntegrationCommandOutputDataOutput$Response.fromJson(
        _result.data!,
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<IntegrationCommandOutputDataOutput$Response> integrationsDelete({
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
    required String integrationId,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options =
        _setStreamType<IntegrationCommandOutputDataOutput$Response>(
          Options(method: 'DELETE', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/sellers/${_pathSegment(sellerId)}/integrations/${_pathSegment(integrationId)}',
                queryParameters: queryParameters,
                data: _data,
                cancelToken: cancelToken,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late IntegrationCommandOutputDataOutput$Response _value;
    try {
      _value = IntegrationCommandOutputDataOutput$Response.fromJson(
        _result.data!,
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<ApiKeyCommandOutputDataOutput$Response> integrationsCreateKey({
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
    required String integrationId,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<ApiKeyCommandOutputDataOutput$Response>(
      Options(method: 'POST', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/api/sellers/${_pathSegment(sellerId)}/integrations/${_pathSegment(integrationId)}/api-keys',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late ApiKeyCommandOutputDataOutput$Response _value;
    try {
      _value = ApiKeyCommandOutputDataOutput$Response.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<ApiKeyCommandOutputDataOutput$Response> integrationsRevokeKey({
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
    required String integrationId,
    required String keyId,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<ApiKeyCommandOutputDataOutput$Response>(
      Options(method: 'DELETE', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/api/sellers/${_pathSegment(sellerId)}/integrations/${_pathSegment(integrationId)}/api-keys/${_pathSegment(keyId)}',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late ApiKeyCommandOutputDataOutput$Response _value;
    try {
      _value = ApiKeyCommandOutputDataOutput$Response.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<WebhookEndpointCommandOutputDataOutput$Response>
  integrationsSetWebhookEndpoint({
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
    required String integrationId,
    required SetWebhookEndpointCommand body,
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
        _setStreamType<WebhookEndpointCommandOutputDataOutput$Response>(
          Options(
                method: 'PUT',
                headers: _headers,
                extra: _extra,
                contentType: 'application/json',
              )
              .compose(
                _dio.options,
                '/api/sellers/${_pathSegment(sellerId)}/integrations/${_pathSegment(integrationId)}/webhook-endpoint',
                queryParameters: queryParameters,
                data: _data,
                cancelToken: cancelToken,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late WebhookEndpointCommandOutputDataOutput$Response _value;
    try {
      _value = WebhookEndpointCommandOutputDataOutput$Response.fromJson(
        _result.data!,
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<WebhookEndpointCommandOutputDataOutput$Response>
  integrationsRemoveWebhookEndpoint({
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
    required String integrationId,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options =
        _setStreamType<WebhookEndpointCommandOutputDataOutput$Response>(
          Options(method: 'DELETE', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/sellers/${_pathSegment(sellerId)}/integrations/${_pathSegment(integrationId)}/webhook-endpoint',
                queryParameters: queryParameters,
                data: _data,
                cancelToken: cancelToken,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late WebhookEndpointCommandOutputDataOutput$Response _value;
    try {
      _value = WebhookEndpointCommandOutputDataOutput$Response.fromJson(
        _result.data!,
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<WebhookEndpointCommandOutputDataOutput$Response>
  integrationsReplaceWebhookSecret({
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
    required String integrationId,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options =
        _setStreamType<WebhookEndpointCommandOutputDataOutput$Response>(
          Options(method: 'POST', headers: _headers, extra: _extra)
              .compose(
                _dio.options,
                '/api/sellers/${_pathSegment(sellerId)}/integrations/${_pathSegment(integrationId)}/webhook-endpoint/secret',
                queryParameters: queryParameters,
                data: _data,
                cancelToken: cancelToken,
              )
              .copyWith(
                baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl),
              ),
        );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late WebhookEndpointCommandOutputDataOutput$Response _value;
    try {
      _value = WebhookEndpointCommandOutputDataOutput$Response.fromJson(
        _result.data!,
      );
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<DeliveriesQueryOutputDataOutput$Response> integrationsDeliveries({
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
    required String integrationId,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<DeliveriesQueryOutputDataOutput$Response>(
      Options(method: 'GET', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/api/sellers/${_pathSegment(sellerId)}/integrations/${_pathSegment(integrationId)}/deliveries',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late DeliveriesQueryOutputDataOutput$Response _value;
    try {
      _value = DeliveriesQueryOutputDataOutput$Response.fromJson(_result.data!);
    } on Object catch (e, s) {
      errorLogger?.logError(e, s, _options, response: _result);
      rethrow;
    }
    return _value;
  }

  @override
  Future<DeliveryCommandOutputDataOutput$Response> integrationsResend({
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
    required String integrationId,
    required String eventId,
  }) async {
    final _extra = <String, dynamic>{};
    _extra.addAll(extra);
    final queryParameters = <String, dynamic>{};
    queryParameters.removeWhere((k, v) => v == null);
    final _headers = <String, dynamic>{r'Accept': 'application/json'};
    _headers.removeWhere((k, v) => v == null);
    const Map<String, dynamic>? _data = null;
    final _options = _setStreamType<DeliveryCommandOutputDataOutput$Response>(
      Options(method: 'POST', headers: _headers, extra: _extra)
          .compose(
            _dio.options,
            '/api/sellers/${_pathSegment(sellerId)}/integrations/${_pathSegment(integrationId)}/events/${_pathSegment(eventId)}/resend',
            queryParameters: queryParameters,
            data: _data,
            cancelToken: cancelToken,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final _result = await _dio.fetch<Map<String, Object?>>(_options);
    late DeliveryCommandOutputDataOutput$Response _value;
    try {
      _value = DeliveryCommandOutputDataOutput$Response.fromJson(_result.data!);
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
