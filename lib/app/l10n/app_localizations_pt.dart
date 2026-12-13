// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Moneta';

  @override
  String get tagline => 'Pagamentos para pequenos vendedores';

  @override
  String get homeIntro =>
      'Pagamentos com cartão e Pix, assinaturas e notas fiscais, pelas suas próprias contas de pagamento.';

  @override
  String get notFoundTitle => 'Página não encontrada';

  @override
  String get notFoundBody => 'Este endereço não leva a nenhuma página.';

  @override
  String get goHome => 'Ir para a página inicial';
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');
}
