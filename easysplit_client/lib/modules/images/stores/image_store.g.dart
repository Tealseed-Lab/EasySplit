// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ImageStore on ImageStoreBase, Store {
  late final _$_noTextDetectedAtom =
      Atom(name: 'ImageStoreBase._noTextDetected', context: context);

  bool get noTextDetected {
    _$_noTextDetectedAtom.reportRead();
    return super._noTextDetected;
  }

  @override
  bool get _noTextDetected => noTextDetected;

  @override
  set _noTextDetected(bool value) {
    _$_noTextDetectedAtom.reportWrite(value, super._noTextDetected, () {
      super._noTextDetected = value;
    });
  }

  late final _$pickImageFromSourceAsyncAction =
      AsyncAction('ImageStoreBase.pickImageFromSource', context: context);

  @override
  Future<File?> pickImageFromSource(ReceiptImageSource source) {
    return _$pickImageFromSourceAsyncAction
        .run(() => super.pickImageFromSource(source));
  }

  late final _$uploadImageAsyncAction =
      AsyncAction('ImageStoreBase.uploadImage', context: context);

  @override
  Future<bool> uploadImage(File file) {
    return _$uploadImageAsyncAction.run(() => super.uploadImage(file));
  }

  @override
  String toString() {
    return '''

    ''';
  }
}
