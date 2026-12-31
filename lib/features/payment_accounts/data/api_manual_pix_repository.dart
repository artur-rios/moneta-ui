import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../domain/manual_pix.dart';

final manualPixRepositoryProvider = Provider<ManualPixRepository>(
  (ref) => ApiManualPixRepository(ref.watch(apiProvider)),
);

/// [ManualPixRepository] over the generated client.
class ApiManualPixRepository implements ManualPixRepository {
  ApiManualPixRepository(this._api);

  /// The API's field messages (Moneta's ManualPixMessages).
  static const _fields = <String, (ManualPixField, ManualPixFieldProblem)>{
    'Pix key is required.': (
      ManualPixField.pixKey,
      ManualPixFieldProblem.required,
    ),
    'Pix key must be a valid CPF, CNPJ, email, phone or random key.': (
      ManualPixField.pixKey,
      ManualPixFieldProblem.invalid,
    ),
    "Receiver's name is required.": (
      ManualPixField.receiverName,
      ManualPixFieldProblem.required,
    ),
    "Receiver's name must be at most 25 characters.": (
      ManualPixField.receiverName,
      ManualPixFieldProblem.tooLong,
    ),
    "Receiver's city is required.": (
      ManualPixField.receiverCity,
      ManualPixFieldProblem.required,
    ),
    "Receiver's city must be at most 15 characters.": (
      ManualPixField.receiverCity,
      ManualPixFieldProblem.tooLong,
    ),
  };

  final api.Api _api;

  @override
  Future<ManualPix> read(String sellerId) async {
    final data = (await _api.manualPix.manualPixGet(sellerId: sellerId)).data;
    return ManualPix(
      on: data?.on2 ?? false,
      pixKey: data?.pixKey,
      receiverName: data?.receiverName,
      receiverCity: data?.receiverCity,
    );
  }

  @override
  Future<ManualPixChange> turnOn(
    String sellerId, {
    required String pixKey,
    required String receiverName,
    required String receiverCity,
  }) async {
    try {
      final data = (await _api.manualPix.manualPixTurnOn(
        sellerId: sellerId,
        body: api.TurnManualPixOnCommand(
          pixKey: pixKey,
          receiverName: receiverName,
          receiverCity: receiverCity,
        ),
      )).data;
      return ManualPixChanged(_changed(data));
    } on Object catch (error) {
      final fields = {
        for (final message in ApiFailure.from(error).errors)
          if (_fields[message] case (final field, final problem))
            field: problem,
      };
      return fields.isEmpty
          ? const ManualPixUnavailable()
          : ManualPixInvalid(fields);
    }
  }

  @override
  Future<ManualPixChange> turnOff(String sellerId) async {
    try {
      final data = (await _api.manualPix.manualPixTurnOff(sellerId: sellerId))
          .data;
      return ManualPixChanged(_changed(data));
    } on Object {
      return const ManualPixUnavailable();
    }
  }

  static ManualPix _changed(api.ManualPixCommandOutput? data) => ManualPix(
    on: data?.on2 ?? false,
    pixKey: data?.pixKey,
    receiverName: data?.receiverName,
    receiverCity: data?.receiverCity,
  );
}
