import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Preferencias globales de la clínica / veterinario (bilingüe, peso y moneda).
class UserPreferences {
  const UserPreferences({
    this.languageCode = 'es',
    this.weightUnit = 'kg',
    this.currency = 'USD',
  });

  final String languageCode; // 'es' | 'en'
  final String weightUnit; // 'kg' | 'lb'
  final String currency; // 'USD' | 'CLP' | 'COP' | 'MXN' | 'EUR'

  UserPreferences copyWith({
    String? languageCode,
    String? weightUnit,
    String? currency,
  }) {
    return UserPreferences(
      languageCode: languageCode ?? this.languageCode,
      weightUnit: weightUnit ?? this.weightUnit,
      currency: currency ?? this.currency,
    );
  }
}

class UserPreferencesNotifier extends Notifier<UserPreferences> {
  @override
  UserPreferences build() => const UserPreferences();

  void setLanguage(String code) => state = state.copyWith(languageCode: code);
  void setWeightUnit(String unit) => state = state.copyWith(weightUnit: unit);
  void setCurrency(String currency) => state = state.copyWith(currency: currency);
}

final userPreferencesProvider =
    NotifierProvider<UserPreferencesNotifier, UserPreferences>(
  UserPreferencesNotifier.new,
);
