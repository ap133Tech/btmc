import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/get_language.dart';
import '../../domain/usecases/set_language.dart';

/// Presentation Cubit managing the active [Locale] state using Clean Architecture.
///
/// Interacts with domain use cases ([GetLanguage], [SetLanguage]) to fetch and persist
/// the selected language.
@lazySingleton
class LanguageCubit extends Cubit<Locale> {
  LanguageCubit(this._getLanguage, this._setLanguage)
    : super(const Locale('en')) {
    _loadLanguage();
  }

  final GetLanguage _getLanguage;
  final SetLanguage _setLanguage;

  Future<void> _loadLanguage() async {
    final result = await _getLanguage(const NoParams());
    result.when(
      (code) => emit(Locale(code)),
      (failure) => emit(const Locale('en')),
    );
  }

  Future<void> changeLanguage(String code) async {
    if (state.languageCode == code) return;
    emit(Locale(code));
    await _setLanguage(code);
  }
}
