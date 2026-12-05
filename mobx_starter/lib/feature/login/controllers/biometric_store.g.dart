// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'biometric_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$BiometricStore on BiometricStoreBase, Store {
  late final _$availableAtom = Atom(
    name: 'BiometricStoreBase.available',
    context: context,
  );

  @override
  bool get available {
    _$availableAtom.reportRead();
    return super.available;
  }

  @override
  set available(bool value) {
    _$availableAtom.reportWrite(value, super.available, () {
      super.available = value;
    });
  }

  late final _$enabledAtom = Atom(
    name: 'BiometricStoreBase.enabled',
    context: context,
  );

  @override
  bool get enabled {
    _$enabledAtom.reportRead();
    return super.enabled;
  }

  @override
  set enabled(bool value) {
    _$enabledAtom.reportWrite(value, super.enabled, () {
      super.enabled = value;
    });
  }

  late final _$kindAtom = Atom(
    name: 'BiometricStoreBase.kind',
    context: context,
  );

  @override
  BiometricKind get kind {
    _$kindAtom.reportRead();
    return super.kind;
  }

  @override
  set kind(BiometricKind value) {
    _$kindAtom.reportWrite(value, super.kind, () {
      super.kind = value;
    });
  }

  late final _$refreshAsyncAction = AsyncAction(
    'BiometricStoreBase.refresh',
    context: context,
  );

  @override
  Future<void> refresh() {
    return _$refreshAsyncAction.run(() => super.refresh());
  }

  late final _$setEnabledAsyncAction = AsyncAction(
    'BiometricStoreBase.setEnabled',
    context: context,
  );

  @override
  Future<void> setEnabled(bool value) {
    return _$setEnabledAsyncAction.run(() => super.setEnabled(value));
  }

  @override
  String toString() {
    return '''
available: ${available},
enabled: ${enabled},
kind: ${kind}
    ''';
  }
}
