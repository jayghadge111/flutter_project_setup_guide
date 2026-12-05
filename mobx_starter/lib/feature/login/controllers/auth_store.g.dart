// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$AuthStore on AuthStoreBase, Store {
  Computed<bool>? _$isAuthenticatedComputed;

  @override
  bool get isAuthenticated => (_$isAuthenticatedComputed ??= Computed<bool>(
    () => super.isAuthenticated,
    name: 'AuthStoreBase.isAuthenticated',
  )).value;

  late final _$statusAtom = Atom(
    name: 'AuthStoreBase.status',
    context: context,
  );

  @override
  AuthStatus get status {
    _$statusAtom.reportRead();
    return super.status;
  }

  @override
  set status(AuthStatus value) {
    _$statusAtom.reportWrite(value, super.status, () {
      super.status = value;
    });
  }

  late final _$userAtom = Atom(name: 'AuthStoreBase.user', context: context);

  @override
  LoginResPayload? get user {
    _$userAtom.reportRead();
    return super.user;
  }

  @override
  set user(LoginResPayload? value) {
    _$userAtom.reportWrite(value, super.user, () {
      super.user = value;
    });
  }

  late final _$initializeAsyncAction = AsyncAction(
    'AuthStoreBase.initialize',
    context: context,
  );

  @override
  Future<void> initialize() {
    return _$initializeAsyncAction.run(() => super.initialize());
  }

  late final _$unlockAsyncAction = AsyncAction(
    'AuthStoreBase.unlock',
    context: context,
  );

  @override
  Future<bool> unlock() {
    return _$unlockAsyncAction.run(() => super.unlock());
  }

  late final _$logoutAsyncAction = AsyncAction(
    'AuthStoreBase.logout',
    context: context,
  );

  @override
  Future<void> logout({String message = AppMessages.logoutSuccess}) {
    return _$logoutAsyncAction.run(() => super.logout(message: message));
  }

  late final _$AuthStoreBaseActionController = ActionController(
    name: 'AuthStoreBase',
    context: context,
  );

  @override
  void setAuthenticated(LoginResPayload value) {
    final _$actionInfo = _$AuthStoreBaseActionController.startAction(
      name: 'AuthStoreBase.setAuthenticated',
    );
    try {
      return super.setAuthenticated(value);
    } finally {
      _$AuthStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void onSessionExpired() {
    final _$actionInfo = _$AuthStoreBaseActionController.startAction(
      name: 'AuthStoreBase.onSessionExpired',
    );
    try {
      return super.onSessionExpired();
    } finally {
      _$AuthStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
status: ${status},
user: ${user},
isAuthenticated: ${isAuthenticated}
    ''';
  }
}
