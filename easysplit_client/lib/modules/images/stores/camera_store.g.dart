// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'camera_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$CameraStore on CameraStoreBase, Store {
  late final _$_camerasAtom =
      Atom(name: 'CameraStoreBase._cameras', context: context);

  List<CameraDescription> get cameras {
    _$_camerasAtom.reportRead();
    return super._cameras;
  }

  @override
  List<CameraDescription> get _cameras => cameras;

  @override
  set _cameras(List<CameraDescription> value) {
    _$_camerasAtom.reportWrite(value, super._cameras, () {
      super._cameras = value;
    });
  }

  late final _$_controllerAtom =
      Atom(name: 'CameraStoreBase._controller', context: context);

  CameraController? get controller {
    _$_controllerAtom.reportRead();
    return super._controller;
  }

  @override
  CameraController? get _controller => controller;

  @override
  set _controller(CameraController? value) {
    _$_controllerAtom.reportWrite(value, super._controller, () {
      super._controller = value;
    });
  }

  late final _$_isCameraAvailableAtom =
      Atom(name: 'CameraStoreBase._isCameraAvailable', context: context);

  bool get isCameraAvailable {
    _$_isCameraAvailableAtom.reportRead();
    return super._isCameraAvailable;
  }

  @override
  bool get _isCameraAvailable => isCameraAvailable;

  @override
  set _isCameraAvailable(bool value) {
    _$_isCameraAvailableAtom.reportWrite(value, super._isCameraAvailable, () {
      super._isCameraAvailable = value;
    });
  }

  late final _$_isCheckingPermissionsAtom =
      Atom(name: 'CameraStoreBase._isCheckingPermissions', context: context);

  bool get isCheckingPermissions {
    _$_isCheckingPermissionsAtom.reportRead();
    return super._isCheckingPermissions;
  }

  @override
  bool get _isCheckingPermissions => isCheckingPermissions;

  @override
  set _isCheckingPermissions(bool value) {
    _$_isCheckingPermissionsAtom
        .reportWrite(value, super._isCheckingPermissions, () {
      super._isCheckingPermissions = value;
    });
  }

  late final _$_isControllerDisposedAtom =
      Atom(name: 'CameraStoreBase._isControllerDisposed', context: context);

  bool get isControllerDisposed {
    _$_isControllerDisposedAtom.reportRead();
    return super._isControllerDisposed;
  }

  @override
  bool get _isControllerDisposed => isControllerDisposed;

  @override
  set _isControllerDisposed(bool value) {
    _$_isControllerDisposedAtom.reportWrite(value, super._isControllerDisposed,
        () {
      super._isControllerDisposed = value;
    });
  }

  late final _$_isPermissionDeniedAtom =
      Atom(name: 'CameraStoreBase._isPermissionDenied', context: context);

  bool get isPermissionDenied {
    _$_isPermissionDeniedAtom.reportRead();
    return super._isPermissionDenied;
  }

  @override
  bool get _isPermissionDenied => isPermissionDenied;

  @override
  set _isPermissionDenied(bool value) {
    _$_isPermissionDeniedAtom.reportWrite(value, super._isPermissionDenied, () {
      super._isPermissionDenied = value;
    });
  }

  late final _$_firstTimeInitializedAtom =
      Atom(name: 'CameraStoreBase._firstTimeInitialized', context: context);

  bool get firstTimeInitialized {
    _$_firstTimeInitializedAtom.reportRead();
    return super._firstTimeInitialized;
  }

  @override
  bool get _firstTimeInitialized => firstTimeInitialized;

  @override
  set _firstTimeInitialized(bool value) {
    _$_firstTimeInitializedAtom.reportWrite(value, super._firstTimeInitialized,
        () {
      super._firstTimeInitialized = value;
    });
  }

  late final _$checkPermissionsAndInitializeCameraAsyncAction = AsyncAction(
      'CameraStoreBase.checkPermissionsAndInitializeCamera',
      context: context);

  @override
  Future<void> checkPermissionsAndInitializeCamera({bool init = false}) {
    return _$checkPermissionsAndInitializeCameraAsyncAction
        .run(() => super.checkPermissionsAndInitializeCamera(init: init));
  }

  late final _$initializeCameraAsyncAction =
      AsyncAction('CameraStoreBase.initializeCamera', context: context);

  @override
  Future<void> initializeCamera() {
    return _$initializeCameraAsyncAction.run(() => super.initializeCamera());
  }

  late final _$disposeControllerAsyncAction =
      AsyncAction('CameraStoreBase.disposeController', context: context);

  @override
  Future<void> disposeController() {
    return _$disposeControllerAsyncAction.run(() => super.disposeController());
  }

  late final _$capturePhotoAsyncAction =
      AsyncAction('CameraStoreBase.capturePhoto', context: context);

  @override
  Future<XFile?> capturePhoto() {
    return _$capturePhotoAsyncAction.run(() => super.capturePhoto());
  }

  @override
  String toString() {
    return '''

    ''';
  }
}
