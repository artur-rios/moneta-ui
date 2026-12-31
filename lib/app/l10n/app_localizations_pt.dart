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
      'Pagamentos com cartão, assinaturas e recibos, pela sua própria conta Stripe.';

  @override
  String get notFoundTitle => 'Página não encontrada';

  @override
  String get notFoundBody => 'Este endereço não leva a nenhuma página.';

  @override
  String get goHome => 'Ir para a página inicial';

  @override
  String get signIn => 'Entrar';

  @override
  String get signOut => 'Sair';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Senha';

  @override
  String get signInIntro => 'Entre com seu email e sua senha.';

  @override
  String get twoFactorTitle => 'Verificação em duas etapas';

  @override
  String get twoFactorIntro =>
      'Digite o código do seu aplicativo autenticador ou o que recebeu por email.';

  @override
  String get codeLabel => 'Código';

  @override
  String get recoveryCodeLabel => 'Código de recuperação';

  @override
  String get useRecoveryCode => 'Usar um código de recuperação';

  @override
  String get useCode => 'Usar um código';

  @override
  String get verify => 'Verificar';

  @override
  String get resendCode => 'Enviar o código de novo';

  @override
  String get codeResent =>
      'Se o código foi enviado por email, um novo está a caminho.';

  @override
  String get startOver => 'Recomeçar';

  @override
  String get signInInvalidCredentials => 'O email ou a senha estão incorretos.';

  @override
  String get signInCodeRejected =>
      'O código está incorreto ou já foi usado, ou a verificação expirou.';

  @override
  String get signInNoAccess => 'Esta conta não tem acesso ao Moneta.';

  @override
  String get signInRestricted =>
      'O tratamento dos dados da sua conta está restrito, por isso o Moneta não pode ser usado.';

  @override
  String get signInTooMany =>
      'Muitas tentativas. Tente de novo em alguns minutos.';

  @override
  String get signInInvalidRequest => 'Preencha todos os campos.';

  @override
  String get signInUnavailable =>
      'A entrada está indisponível agora. Tente de novo mais tarde.';

  @override
  String get fieldRequired => 'Obrigatório';

  @override
  String get platformTitle => 'Plataforma';

  @override
  String get sellerInvitationsTitle => 'Convites de vendedores';

  @override
  String get sellerInvitationsIntro =>
      'Convide uma pessoa para criar um vendedor e ser o seu primeiro Proprietário. O link vale por 7 dias.';

  @override
  String get inviteEmailLabel => 'Email do convidado';

  @override
  String get sendInvitation => 'Enviar convite';

  @override
  String invitationSent(String email) {
    return 'Convite enviado para $email.';
  }

  @override
  String get invitationEmailInvalid => 'Digite um endereço de email válido.';

  @override
  String get invitationAlreadyOpenTitle => 'Convite já aberto';

  @override
  String invitationAlreadyOpenBody(String email) {
    return '$email já tem um convite aberto. Revogar e enviar um novo?';
  }

  @override
  String get revokeAndResend => 'Revogar e enviar de novo';

  @override
  String get cancel => 'Cancelar';

  @override
  String get heimdallUnavailable =>
      'O Heimdall está indisponível, então nada foi enviado. Tente de novo mais tarde.';

  @override
  String get heimdallRefused =>
      'O Heimdall recusou o convite. No Heimdall, permita que o aplicativo do Moneta envie convites de cadastro e mantenha o escopo do Moneta somente por convite.';

  @override
  String get requestUnavailable =>
      'O Moneta está indisponível agora. Tente de novo mais tarde.';

  @override
  String get revoke => 'Revogar';

  @override
  String get revokeTitle => 'Revogar este convite?';

  @override
  String revokeBody(String email) {
    return 'O link enviado para $email deixa de funcionar na hora.';
  }

  @override
  String get invitationRevoked => 'Convite revogado.';

  @override
  String get invitationAlreadyUsed => 'Este convite já foi usado.';

  @override
  String get invitationAlreadyRevoked => 'Este convite já foi revogado.';

  @override
  String get invitationAlreadyExpired => 'Este convite já expirou.';

  @override
  String get invitationNotFound => 'Este convite não existe mais.';

  @override
  String get noInvitations => 'Nenhum convite de vendedor ainda.';

  @override
  String get stateOpen => 'Aberto';

  @override
  String get stateAccepted => 'Usado';

  @override
  String get stateRevoked => 'Revogado';

  @override
  String get stateExpired => 'Expirado';

  @override
  String expiresOn(String date) {
    return 'Expira em $date';
  }

  @override
  String get emailNotYetSent => 'Email ainda não enviado';

  @override
  String get emailGivenUp => 'Não foi possível enviar o email';

  @override
  String get alreadyRegistered => 'Já tem uma conta';

  @override
  String get listUnavailable => 'Não foi possível carregar os convites.';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get invitationTitle =>
      'Você foi convidado a criar um vendedor no Moneta.';

  @override
  String invitationSentTo(String email, String date) {
    return 'Ele foi enviado para $email e vale até $date.';
  }

  @override
  String get invitationSignInFirst =>
      'Crie sua conta para aceitá-lo, ou entre se já tiver uma.';

  @override
  String get sellerNameLabel => 'Nome do vendedor';

  @override
  String get sellerCountryLabel => 'País';

  @override
  String get acceptInvitation => 'Criar o vendedor';

  @override
  String get invitationDoesNotExist => 'Este convite não existe.';

  @override
  String get invitationUsedAskNew =>
      'Este convite já foi usado. Peça um novo a quem convidou você.';

  @override
  String get invitationRevokedAskNew =>
      'Este convite foi revogado. Peça um novo a quem convidou você.';

  @override
  String get invitationExpiredAskNew =>
      'Este convite expirou. Peça um novo a quem convidou você.';

  @override
  String invitationOtherAddress(String email) {
    return 'Este convite foi enviado para $email. Entre com esse endereço.';
  }

  @override
  String get fieldTooLong => 'No máximo 100 caracteres';

  @override
  String get countryUnknown => 'Escolha um país da lista';

  @override
  String get sellerFirstSteps => 'Para começar a cobrar:';

  @override
  String get suggestPaymentAccount => 'Conectar uma conta de pagamento';

  @override
  String get suggestPaymentAccountBody =>
      'Vincule sua conta Stripe, para que os pagamentos dos seus clientes cheguem até você.';

  @override
  String get suggestIntegration => 'Criar uma integração';

  @override
  String get suggestIntegrationBody =>
      'Dê ao seu aplicativo uma chave de API e um endereço de webhook, para que ele possa abrir checkouts.';

  @override
  String get roleOwner => 'Proprietário';

  @override
  String get roleAdmin => 'Administrador';

  @override
  String get roleViewer => 'Leitor';

  @override
  String get sellerSuspended => 'Suspenso';

  @override
  String get notAMember => 'Você não é membro deste vendedor.';

  @override
  String get yourSellers => 'Seus vendedores';

  @override
  String get noSellersYet =>
      'Você ainda não é membro de nenhum vendedor. Abra o link do seu convite para criar um ou participar dele.';

  @override
  String get chooseSeller => 'Vendedor';

  @override
  String get sellersUnavailable => 'Não foi possível carregar seus vendedores.';

  @override
  String get platformSellersTitle => 'Vendedores';

  @override
  String get platformSellersIntro =>
      'Todos os vendedores, o estado de cada um e o tamanho da equipe. Suspender um vendedor interrompe seus aplicativos, checkouts e renovações; seus membros ainda podem entrar e consultar.';

  @override
  String get noSellers => 'Nenhum vendedor ainda.';

  @override
  String get stateActive => 'Ativo';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membros',
      one: '1 membro',
    );
    return '$_temp0';
  }

  @override
  String createdOn(String date) {
    return 'criado em $date';
  }

  @override
  String get suspend => 'Suspender';

  @override
  String get reactivate => 'Reativar';

  @override
  String suspendTitle(String name) {
    return 'Suspender $name?';
  }

  @override
  String suspendBody(String name) {
    return 'Os aplicativos e checkouts de $name serão recusados e suas assinaturas vão aguardar. Seus membros ainda podem entrar e consultar, sem alterar nada. Você pode reativá-lo depois.';
  }

  @override
  String reactivateTitle(String name) {
    return 'Reativar $name?';
  }

  @override
  String reactivateBody(String name) {
    return '$name poderá vender de novo, e as renovações que venceram nesse período serão feitas.';
  }

  @override
  String sellerWasSuspended(String name) {
    return '$name foi suspenso.';
  }

  @override
  String sellerWasReactivated(String name) {
    return '$name foi reativado.';
  }

  @override
  String get sellerNotFound => 'Este vendedor não existe.';

  @override
  String get sellerAlreadySuspended => 'Este vendedor já está suspenso.';

  @override
  String get sellerAlreadyActive => 'Este vendedor já está ativo.';

  @override
  String get sellerSuspendedReadOnly =>
      'O operador do Moneta suspendeu este vendedor. Você pode ver tudo, mas não pode alterar nada até que ele seja reativado.';

  @override
  String get teamTitle => 'Equipe';

  @override
  String get teamMembers => 'Membros';

  @override
  String get teamOpenInvitations => 'Convites em aberto';

  @override
  String get teamNoInvitations => 'Nenhum convite em aberto.';

  @override
  String get teamRoleLabel => 'Papel';

  @override
  String get teamAlreadyMember => 'Este endereço já é membro do vendedor.';

  @override
  String get teamAlreadyInvited => 'Este endereço já tem um convite em aberto.';

  @override
  String get teamRoleForbids => 'Seu papel não permite isso.';

  @override
  String get teamHeimdallRefused =>
      'O Heimdall recusou o convite, então ele não foi enviado. Fale com o operador do Moneta.';

  @override
  String memberInvitationTitle(String seller, String role) {
    return 'Você foi convidado a participar de $seller no Moneta como $role.';
  }

  @override
  String get joinSeller => 'Participar do vendedor';

  @override
  String get invitationAlreadyMember => 'Você já é membro deste vendedor.';

  @override
  String get memberActions => 'Ações do membro';

  @override
  String get changeRole => 'Mudar papel';

  @override
  String changeRoleTitle(String name) {
    return 'Mudar o papel de $name';
  }

  @override
  String get save => 'Salvar';

  @override
  String get roleChanged => 'Papel alterado.';

  @override
  String get removeMember => 'Remover';

  @override
  String get removeMemberTitle => 'Remover membro?';

  @override
  String removeMemberBody(String name) {
    return '$name perde o acesso a este vendedor na hora.';
  }

  @override
  String get memberRemoved => 'Membro removido.';

  @override
  String get leaveSeller => 'Sair deste vendedor';

  @override
  String leaveTitle(String seller) {
    return 'Sair de $seller?';
  }

  @override
  String get leaveBody =>
      'Você perde o acesso na hora. Para voltar, um Proprietário precisa convidar você de novo.';

  @override
  String get leave => 'Sair';

  @override
  String teamLeft(String seller) {
    return 'Você saiu de $seller.';
  }

  @override
  String get teamLastOwner =>
      'O vendedor precisa manter um Proprietário: torne outro membro Proprietário antes.';

  @override
  String get noLongerMember => 'Você não é mais membro deste vendedor.';

  @override
  String get memberNotFound => 'Este membro não está mais no vendedor.';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsReadOnly =>
      'Só Proprietários e Administradores podem alterar as configurações.';

  @override
  String get settingsTaxNumberLabel => 'Número fiscal (CNPJ ou CPF no Brasil)';

  @override
  String get settingsSuspensionLabel => 'Período de suspensão (dias)';

  @override
  String get settingsSuspensionHelp =>
      'Quanto tempo uma assinatura não paga fica suspensa antes de ser cancelada: de 1 a 90 dias. Um novo período vale para as assinaturas suspensas daqui em diante.';

  @override
  String get settingsRetentionLabel => 'Período de retenção (anos)';

  @override
  String get settingsRetentionHelp =>
      'Por quanto tempo cobranças, pagamentos, reembolsos e recibos são guardados antes de serem apagados: pelo menos 5 anos.';

  @override
  String get settingsCouponCodes =>
      'Clientes podem digitar códigos de cupom no checkout';

  @override
  String get settingsSaved => 'Configurações salvas.';

  @override
  String get settingsTaxNumberInvalid => 'Informe um CNPJ ou CPF válido';

  @override
  String get settingsTaxNumberTooLong => 'No máximo 32 caracteres';

  @override
  String get settingsSuspensionRange => 'Entre 1 e 90 dias';

  @override
  String get settingsRetentionRange => 'Entre 5 e 100 anos';

  @override
  String get settingsTaxNumberNeeded =>
      'Desligue as notas fiscais antes de apagar o número fiscal.';

  @override
  String get paymentAccountsTitle => 'Contas de pagamento';

  @override
  String get paymentAccountsNone =>
      'Nenhuma conta de pagamento conectada ainda.';

  @override
  String get paymentAccountsReadOnly =>
      'Só Proprietários podem conectar e alterar contas de pagamento.';

  @override
  String get paymentAccountsConnectOne => 'Conectar uma conta';

  @override
  String get paymentAccountsNotificationAddress =>
      'Endereço de notificações: cadastre-o na empresa';

  @override
  String get paymentAccountsAddressCopied => 'Endereço copiado';

  @override
  String get copy => 'Copiar';

  @override
  String get methodCard => 'Cartão';

  @override
  String get methodPix => 'Pix';

  @override
  String get connect => 'Conectar';

  @override
  String connectTitle(String company) {
    return 'Conectar $company';
  }

  @override
  String get connectSecretsNote =>
      'Os segredos são guardados criptografados, e só os quatro últimos caracteres aparecem.';

  @override
  String get connectCompanyTaken =>
      'Este vendedor já tem uma conta nesta empresa. Substitua as credenciais dela.';

  @override
  String get connectRejected => 'A empresa recusou estas credenciais.';

  @override
  String get connectLiveOutsideProduction =>
      'Estas são credenciais de produção. Fora da produção, conecte a conta de teste da empresa.';

  @override
  String get connectSandboxInProduction =>
      'Estas são credenciais de teste. Na produção, conecte a conta real da empresa.';

  @override
  String get connectNothingToServe =>
      'A Moneta não consegue receber por esta conta: ela não aceita cartões em BRL nem em USD.';

  @override
  String get connectCompanyUnavailable =>
      'Não foi possível falar com a empresa. Tente mais tarde.';

  @override
  String get paymentOrdersTitle => 'Ordem das contas';

  @override
  String get paymentOrdersIntro =>
      'Para cada forma de pagamento e moeda, os checkouts usam a primeira conta e passam para a seguinte quando uma empresa falha.';

  @override
  String get paymentOrderEmpty => 'Nenhuma conta atende esta ordem ainda.';

  @override
  String get paymentOrderSingle => 'Só uma conta atende esta ordem.';

  @override
  String get paymentOrdersSaved => 'Ordem das contas salva.';

  @override
  String get paymentOrdersStale =>
      'As contas de pagamento mudaram enquanto isso. Aqui estão de novo.';

  @override
  String get manualPixTitle => 'Pix manual';

  @override
  String get manualPixIntro =>
      'O Pix manual é o último recurso de um checkout em BRL quando nenhuma conta de pagamento pode receber por Pix: o cliente paga direto na sua chave Pix, fora de qualquer empresa de pagamento. O Moneta não vê o dinheiro chegar, então cada pagamento fica aguardando até você confirmar manualmente.';

  @override
  String get manualPixReadOnly =>
      'Só Proprietários podem ativar e desativar o Pix manual.';

  @override
  String get manualPixOn => 'Ativado';

  @override
  String get manualPixOff => 'Desativado';

  @override
  String get manualPixKeyLabel => 'Chave Pix';

  @override
  String get manualPixKeyHelp =>
      'CPF, CNPJ, email, telefone com o código do país (+5511987654321) ou chave aleatória.';

  @override
  String get manualPixKeyInvalid =>
      'Digite um CPF, CNPJ, email, telefone (+55…) ou chave aleatória válida.';

  @override
  String get manualPixReceiverNameLabel => 'Nome do recebedor';

  @override
  String get manualPixReceiverHelp =>
      'O nome e a cidade vão no QR code do pagamento, que leva no máximo 25 caracteres do nome e 15 da cidade.';

  @override
  String get manualPixReceiverCityLabel => 'Cidade do recebedor';

  @override
  String manualPixTooLong(int max) {
    return 'No máximo $max caracteres';
  }

  @override
  String get manualPixTurnOn => 'Ativar';

  @override
  String get manualPixTurnOff => 'Desativar';

  @override
  String get manualPixTurnedOn => 'Pix manual ativado.';

  @override
  String get manualPixTurnedOff => 'Pix manual desativado.';

  @override
  String get manualPixSaved => 'Pix manual salvo.';

  @override
  String get manualPixPaymentsTitle => 'Pagamentos por Pix manual';

  @override
  String get manualPixPaymentsIntro =>
      'Os clientes que escolhem Pix num checkout pagam na sua própria chave Pix. Procure cada pagamento na sua conta bancária pelo valor e pela referência e então confirme. Rejeite se o dinheiro não chegou.';

  @override
  String get manualPixPaymentsReadOnly =>
      'Só Owners e Admins podem confirmar ou rejeitar pagamentos.';

  @override
  String get manualPixPaymentsEmpty =>
      'Nenhum pagamento por Pix manual está aguardando.';

  @override
  String get manualPixPaymentsMore =>
      'Só os 200 pagamentos que aguardam há mais tempo são mostrados.';

  @override
  String manualPixPaymentSummary(String customer, String amount) {
    return '$customer · $amount';
  }

  @override
  String get manualPixPaymentCustomerUnknown => 'Cliente';

  @override
  String manualPixPaymentReference(String reference) {
    return 'Referência $reference';
  }

  @override
  String manualPixPaymentProduct(String product) {
    return 'Para $product';
  }

  @override
  String manualPixPaymentWaitingSince(String date) {
    return 'Aguardando desde $date';
  }

  @override
  String get manualPixPaymentCheckoutEnded =>
      'O checkout deste pagamento já terminou. Confirmá-lo registra o pagamento e não inicia nada: você mesmo terá de devolver o dinheiro ao cliente.';

  @override
  String get manualPixPaymentConfirm => 'Confirmar';

  @override
  String get manualPixPaymentReject => 'Rejeitar';

  @override
  String get manualPixPaymentConfirmTitle => 'Confirmar este pagamento?';

  @override
  String manualPixPaymentConfirmBody(String amount, String reference) {
    return 'Confirme só depois de ver $amount com a referência $reference na sua conta bancária. Isso não pode ser desfeito.';
  }

  @override
  String manualPixPaymentConfirmEndedBody(String amount) {
    return 'O checkout deste pagamento já terminou, então confirmá-lo não inicia nada: você mesmo terá de devolver $amount ao cliente. Isso não pode ser desfeito.';
  }

  @override
  String get manualPixPaymentRejectTitle => 'Rejeitar este pagamento?';

  @override
  String manualPixPaymentRejectBody(String amount, String reference) {
    return 'Rejeite só se $amount com a referência $reference não chegou à sua conta bancária. O cliente pode pagar de novo enquanto o checkout estiver aberto. Isso não pode ser desfeito.';
  }

  @override
  String get manualPixPaymentConfirmed => 'Pagamento confirmado.';

  @override
  String get manualPixPaymentRejected => 'Pagamento rejeitado.';

  @override
  String manualPixPaymentReturn(String amount, String customer) {
    return 'Pagamento confirmado depois que o checkout terminou, então nada foi iniciado. Devolva $amount a $customer você mesmo, pelo seu banco: o Moneta não reembolsa um pagamento por Pix manual.';
  }

  @override
  String get manualPixPaymentAlreadyAnswered =>
      'Este pagamento já foi confirmado ou rejeitado, ou mudou nesse meio-tempo. A lista foi atualizada.';

  @override
  String get manualPixPaymentForbidden =>
      'Você não pode confirmar ou rejeitar pagamentos agora.';

  @override
  String get moveUp => 'Subir';

  @override
  String get moveDown => 'Descer';

  @override
  String replaceTitle(String company) {
    return 'Substituir as credenciais da $company';
  }

  @override
  String get replaceCredentials => 'Substituir credenciais';

  @override
  String get remove => 'Remover';

  @override
  String removeAccountTitle(String company) {
    return 'Remover $company?';
  }

  @override
  String get removeAccountBody =>
      'Ela sai de todas as ordens de pagamento. Os pagamentos já feitos por ela são mantidos.';

  @override
  String removeAccountOnlyOne(String method, String currency) {
    return 'Os checkouts deixarão de oferecer $method em $currency.';
  }

  @override
  String get paymentAccountRemoved => 'Conta de pagamento removida.';

  @override
  String get paymentAccountGone =>
      'Esta conta de pagamento não existe neste vendedor.';

  @override
  String get catalogueTitle => 'Catálogo';

  @override
  String get catalogueReadOnly =>
      'Só Proprietários e Administradores podem alterar o catálogo.';

  @override
  String get productsNone => 'Nenhum produto ainda.';

  @override
  String get newProduct => 'Novo produto';

  @override
  String get editProduct => 'Editar produto';

  @override
  String get productName => 'Nome';

  @override
  String get productDescription => 'Descrição';

  @override
  String get productKindPlan => 'Plano';

  @override
  String get productKindOneOff => 'Avulso';

  @override
  String get productKindFixed => 'O tipo de um produto não pode mudar depois.';

  @override
  String get archived => 'Arquivado';

  @override
  String get archive => 'Arquivar';

  @override
  String get edit => 'Editar';

  @override
  String archiveProductTitle(String name) {
    return 'Arquivar $name?';
  }

  @override
  String get archiveProductBody =>
      'Ele sai dos novos checkouts. As assinaturas dele continuam.';

  @override
  String get productArchived => 'Produto arquivado.';

  @override
  String get addPrice => 'Adicionar preço';

  @override
  String get newPrice => 'Novo preço';

  @override
  String get editPrice => 'Editar preço';

  @override
  String get priceAmountBrl => 'Valor em BRL';

  @override
  String get priceAmountUsd => 'Valor em USD';

  @override
  String get priceAmountInvalid => 'Digite um valor como 49,90.';

  @override
  String get priceAmountRequired =>
      'Digite um valor em BRL, em USD ou nos dois.';

  @override
  String get priceIntervalMonthly => 'Mensal';

  @override
  String get priceIntervalYearly => 'Anual';

  @override
  String get priceTrialDays => 'Dias de teste (opcional)';

  @override
  String get priceTrialInvalid => 'O teste deve ter de 1 a 365 dias.';

  @override
  String get pricePerSeat => 'Cobrado por assento';

  @override
  String get pricePerSeatShort => 'por assento';

  @override
  String get priceUsed =>
      'Um checkout já usou este preço, então os termos dele não podem mudar.';

  @override
  String get priceReplace => 'Criar um novo preço e arquivar este';

  @override
  String get archivePriceTitle => 'Arquivar este preço?';

  @override
  String get priceArchived => 'Preço arquivado.';

  @override
  String priceTrial(int days) {
    return '$days dias de teste';
  }

  @override
  String get couponsTitle => 'Cupons';

  @override
  String get couponsNone => 'Nenhum cupom ainda.';

  @override
  String get newCoupon => 'Novo cupom';

  @override
  String get couponCode => 'Código';

  @override
  String get couponCodeInvalid =>
      'Use até 50 letras, dígitos, hífens e sublinhados.';

  @override
  String get couponKindPercent => 'Porcentagem';

  @override
  String get couponKindAmount => 'Valor fixo';

  @override
  String get couponPercent => 'Porcentagem de desconto';

  @override
  String get couponPercentInvalid =>
      'Digite uma porcentagem acima de 0 e até 100, como 12,5.';

  @override
  String get couponAmount => 'Valor de desconto';

  @override
  String get couponDurationOnce => 'Uma vez';

  @override
  String get couponDurationRepeating => 'Por períodos';

  @override
  String get couponDurationForever => 'Para sempre';

  @override
  String get couponPeriods => 'Número de períodos';

  @override
  String get couponPeriodsInvalid => 'Digite pelo menos 1 período.';

  @override
  String get couponMaxUses => 'Limite de usos (opcional)';

  @override
  String get couponMaxUsesInvalid => 'Digite pelo menos 1.';

  @override
  String get couponSetExpiry => 'Definir validade';

  @override
  String get couponProducts =>
      'Vale para (nenhum selecionado: todos os produtos)';

  @override
  String get couponOnce => 'uma vez';

  @override
  String get couponForever => 'para sempre';

  @override
  String get couponAllProducts => 'todos os produtos';

  @override
  String get archiveCouponBody =>
      'Ele não pode mais ser aplicado. As assinaturas que o usam o mantêm pela duração dele.';

  @override
  String get couponArchived => 'Cupom arquivado.';

  @override
  String couponPercentOff(String percent) {
    return '$percent% de desconto';
  }

  @override
  String couponAmountOff(String amount) {
    return '$amount de desconto';
  }

  @override
  String couponForPeriods(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'por $count períodos',
      one: 'por 1 período',
    );
    return '$_temp0';
  }

  @override
  String couponUntil(String date) {
    return 'até $date';
  }

  @override
  String couponUses(int uses) {
    String _temp0 = intl.Intl.pluralLogic(
      uses,
      locale: localeName,
      other: '$uses usos',
      one: '1 uso',
    );
    return '$_temp0';
  }

  @override
  String couponUsesOf(int uses, int max) {
    return '$uses de $max usos';
  }

  @override
  String archiveCouponTitle(String code) {
    return 'Arquivar $code?';
  }

  @override
  String get integrationsTitle => 'Integrações';

  @override
  String get integrationsNone => 'Nenhuma integração ainda.';

  @override
  String get integrationsReadOnly =>
      'Só Proprietários e Administradores podem alterar as integrações.';

  @override
  String get newIntegration => 'Nova integração';

  @override
  String get integrationName => 'Nome do aplicativo';

  @override
  String get integrationNameRequired => 'Informe o nome do aplicativo.';

  @override
  String get integrationNameTooLong => 'Use no máximo 100 caracteres.';

  @override
  String get integrationKeysNone => 'Nenhuma chave de API ativa.';

  @override
  String get newApiKey => 'Nova chave de API';

  @override
  String get apiKeyCreatedTitle => 'Sua nova chave de API';

  @override
  String get apiKeyShownOnce =>
      'Copie esta chave agora: ela não será mostrada de novo.';

  @override
  String get apiKeyCopied => 'Chave de API copiada.';

  @override
  String get apiKeyDone => 'Já copiei';

  @override
  String apiKeyLine(String prefix, String created, String used) {
    return '$prefix… · criada em $created · $used';
  }

  @override
  String apiKeyLastUsed(String date) {
    return 'Último uso em $date';
  }

  @override
  String get apiKeyNeverUsed => 'Nunca usada';

  @override
  String get revokeApiKey => 'Revogar';

  @override
  String revokeApiKeyTitle(String prefix) {
    return 'Revogar $prefix…?';
  }

  @override
  String get revokeApiKeyBody =>
      'Os aplicativos que usam esta chave são recusados a partir da próxima requisição.';

  @override
  String get apiKeyRevoked => 'Chave de API revogada.';

  @override
  String get deleteIntegration => 'Excluir';

  @override
  String deleteIntegrationTitle(String name) {
    return 'Excluir $name?';
  }

  @override
  String get deleteIntegrationBody =>
      'Suas chaves de API são revogadas, e nada mais é entregue a ela.';

  @override
  String get integrationDeleted => 'Integração excluída.';

  @override
  String get webhookNone => 'Nenhum endpoint de webhook.';

  @override
  String webhookLine(String url) {
    return 'Webhook: $url';
  }

  @override
  String get setEndpoint => 'Definir endpoint de webhook';

  @override
  String get changeEndpoint => 'Alterar endereço';

  @override
  String get endpointUrl => 'Endereço do endpoint';

  @override
  String get endpointUrlInvalid => 'Informe um endereço https.';

  @override
  String get endpointSecretTitle => 'Seu segredo de assinatura';

  @override
  String get secretShownOnce =>
      'Copie este segredo agora: ele não será mostrado de novo.';

  @override
  String get secretCopied => 'Segredo de assinatura copiado.';

  @override
  String get replaceSecret => 'Trocar segredo';

  @override
  String get replaceSecretTitle => 'Trocar o segredo de assinatura?';

  @override
  String get replaceSecretBody =>
      'O segredo atual deixa de assinar na hora: atualize seu app com o novo.';

  @override
  String get removeEndpoint => 'Remover endpoint';

  @override
  String get removeEndpointTitle => 'Remover o endpoint de webhook?';

  @override
  String get removeEndpointBody => 'Nada mais é entregue a este app.';

  @override
  String get endpointRemoved => 'Endpoint de webhook removido.';

  @override
  String get deliveriesTitle => 'Entregas';

  @override
  String get deliveriesNone => 'Nenhuma entrega ainda.';

  @override
  String get deliveryWaiting => 'Aguardando';

  @override
  String get deliveryRetrying => 'Tentando de novo';

  @override
  String get deliveryDelivered => 'Entregue';

  @override
  String get deliveryGivenUp => 'Abandonada';

  @override
  String deliveryAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tentativas',
      one: '1 tentativa',
    );
    return '$_temp0';
  }

  @override
  String deliveryStatus(int code) {
    return 'HTTP $code';
  }

  @override
  String get deliveryNoAnswer => 'sem resposta';

  @override
  String deliveryNext(String date) {
    return 'próxima em $date';
  }

  @override
  String get resendEvent => 'Reenviar';

  @override
  String get eventQueued => 'Evento na fila para entrega.';

  @override
  String get languagePortuguese => 'Português';

  @override
  String get languageEnglish => 'English';

  @override
  String get themeModeTooltip => 'Tema';

  @override
  String get themeModeSystem => 'Sistema';

  @override
  String get themeModeLight => 'Claro';

  @override
  String get themeModeDark => 'Escuro';

  @override
  String get checkoutTitle => 'Pagamento';

  @override
  String get checkoutNotFound =>
      'Este pagamento não existe. Confira o link que o app enviou.';

  @override
  String get checkoutUnreachable =>
      'Não foi possível acessar o pagamento. Confira sua conexão e tente de novo.';

  @override
  String get checkoutTryAgain => 'Tentar de novo';

  @override
  String checkoutSoldBy(String seller) {
    return 'Vendido por $seller';
  }

  @override
  String checkoutQuantity(int quantity) {
    return 'Quantidade: $quantity';
  }

  @override
  String checkoutMonthly(String amount) {
    return '$amount por mês';
  }

  @override
  String checkoutYearly(String amount) {
    return '$amount por ano';
  }

  @override
  String checkoutTrial(int days) {
    return '$days dias grátis';
  }

  @override
  String get checkoutTrialNote =>
      'Seu cartão é salvo agora e cobrado só quando o período grátis terminar.';

  @override
  String get checkoutSubtotal => 'Subtotal';

  @override
  String get checkoutDiscount => 'Desconto';

  @override
  String get checkoutTotal => 'Total';

  @override
  String get checkoutDetailsTitle => 'Seus dados';

  @override
  String get checkoutEmail => 'E-mail';

  @override
  String get checkoutName => 'Nome completo';

  @override
  String get checkoutCountry => 'País de cobrança';

  @override
  String get checkoutCountryHint =>
      'No Brasil o pagamento é em reais (BRL); nos demais países, em dólares (USD).';

  @override
  String get checkoutTaxNumber => 'CPF ou CNPJ';

  @override
  String get checkoutContinue => 'Continuar';

  @override
  String get checkoutChangeDetails => 'Alterar dados';

  @override
  String get checkoutEmailInvalid => 'Digite um e-mail válido.';

  @override
  String get checkoutEmailFixed =>
      'Informado pelo app de onde você veio; não pode ser alterado aqui.';

  @override
  String get checkoutEmailFixedRefused =>
      'Este e-mail foi informado pelo app de onde você veio e não pode ser alterado.';

  @override
  String checkoutCodeSent(String email) {
    return 'Este e-mail já tem conta com este vendedor. Enviamos um código de 6 dígitos para $email: digite-o para continuar.';
  }

  @override
  String get checkoutCode => 'Código';

  @override
  String get checkoutConfirmCode => 'Confirmar';

  @override
  String get checkoutNewCode => 'Enviar um novo código';

  @override
  String checkoutCodeWrong(int tries) {
    String _temp0 = intl.Intl.pluralLogic(
      tries,
      locale: localeName,
      other: 'Este código não está certo. Restam $tries tentativas.',
      one: 'Este código não está certo. Resta 1 tentativa.',
      zero: 'Este código não está certo. Envie um novo código.',
    );
    return '$_temp0';
  }

  @override
  String get checkoutCodeSpent =>
      'Este código não funciona mais. Envie um novo código.';

  @override
  String get checkoutCodeRequired =>
      'Confirme seu e-mail com o código que enviamos para ele antes.';

  @override
  String get checkoutTooManyCodes =>
      'Foram enviados códigos demais para este e-mail. Tente mais tarde.';

  @override
  String get checkoutNameInvalid => 'Digite seu nome, com até 200 caracteres.';

  @override
  String get checkoutCountryInvalid => 'Escolha seu país de cobrança.';

  @override
  String get checkoutTaxNumberMissing => 'Informe seu CPF ou CNPJ.';

  @override
  String get checkoutTaxNumberInvalid => 'Este CPF ou CNPJ não é válido.';

  @override
  String get checkoutCoupon => 'Código de cupom';

  @override
  String get checkoutApplyCoupon => 'Aplicar';

  @override
  String checkoutRemoveCoupon(String code) {
    return 'Remover cupom $code';
  }

  @override
  String get checkoutCouponRejected => 'Este cupom não pode ser usado aqui.';

  @override
  String get checkoutPayByCard => 'Pagar com cartão';

  @override
  String checkoutPay(String amount) {
    return 'Pagar $amount';
  }

  @override
  String get checkoutStartTrial => 'Salvar cartão e começar o período grátis';

  @override
  String get checkoutSaveCard => 'Salvar cartão';

  @override
  String get checkoutGetFree => 'Obter gratuitamente';

  @override
  String get checkoutLeave => 'Sair sem pagar';

  @override
  String get checkoutPaid => 'Pagamento confirmado. Obrigado!';

  @override
  String get checkoutBackToApp => 'Continuar';

  @override
  String get checkoutProcessing => 'Confirmando seu pagamento…';

  @override
  String get checkoutPayByPix => 'Pagar com Pix';

  @override
  String checkoutPixTitle(String amount) {
    return 'Pague $amount com Pix';
  }

  @override
  String get checkoutPixInstructions =>
      'Leia o QR code com o app do seu banco, ou copie o código e cole nele. Confira o valor e o recebedor antes de pagar.';

  @override
  String get checkoutPixQr => 'QR code do pagamento Pix';

  @override
  String get checkoutPixCode => 'Pix copia e cola';

  @override
  String get checkoutPixCopy => 'Copiar código';

  @override
  String get checkoutPixCopied => 'Código copiado.';

  @override
  String checkoutPixWaiting(String seller) {
    return '$seller confirma o pagamento manualmente quando ele chega, o que pode levar algum tempo. Esta página verifica sozinha: você pode deixá-la aberta ou voltar depois.';
  }

  @override
  String checkoutPixRejected(String seller) {
    return '$seller não encontrou o seu pagamento Pix, então ele não foi confirmado. Você pode pagar de novo. Se você pagou, fale com $seller com o comprovante do seu banco.';
  }

  @override
  String get checkoutPixNotOffered =>
      'O Pix não está mais disponível para este pagamento.';

  @override
  String get checkoutExpired =>
      'Este pagamento expirou. Volte ao app para começar de novo.';

  @override
  String get checkoutCanceled => 'Este pagamento foi cancelado.';

  @override
  String get checkoutNotPayable => 'Este pagamento não pode mais ser feito.';

  @override
  String get checkoutSellerSuspended =>
      'Este vendedor não pode receber pagamentos agora.';

  @override
  String get checkoutNoAmountInCurrency =>
      'Este produto não pode ser comprado do seu país.';

  @override
  String get checkoutCardNotOffered =>
      'O pagamento com cartão não está disponível nesta moeda.';

  @override
  String get checkoutDeclined => 'Seu cartão foi recusado. Tente outro cartão.';

  @override
  String get checkoutCardCurrencyMismatch =>
      'Um cartão emitido no Brasil paga somente em reais: escolha Brasil como país de cobrança.';

  @override
  String get checkoutCardAccountFailed =>
      'A empresa de pagamento não conseguiu processar seu cartão. Digite-o de novo.';

  @override
  String get checkoutCardUnavailable =>
      'O pagamento com cartão está indisponível agora. Tente mais tarde.';

  @override
  String get checkoutCardFieldsUnavailable =>
      'Os campos do cartão não carregaram. Confira sua conexão, ou desative o que os bloqueia, e tente de novo.';

  @override
  String get customerLinkRefused =>
      'Este link já foi usado ou expirou. Volte ao app e abra sua cobrança de novo para receber um novo link.';

  @override
  String get customerAreaNoSession =>
      'Sua sessão nesta área terminou. Abra-a de novo pelo app.';

  @override
  String customerAreaGreeting(String name) {
    return 'Olá, $name';
  }

  @override
  String get customerAreaHello => 'Olá';

  @override
  String customerAreaIntro(String seller) {
    return 'Esta é a sua área de cobrança com $seller.';
  }

  @override
  String customerAreaBack(String seller) {
    return 'Voltar para $seller';
  }

  @override
  String get customerSignInTitle => 'Entre na sua área de cobrança';

  @override
  String get customerSignInIntro =>
      'Digite o e-mail que você usa com este vendedor. Enviaremos um link que funciona uma vez, por 15 minutos.';

  @override
  String get customerSignInSend => 'Enviar link por e-mail';

  @override
  String get customerSignInSent =>
      'Se este e-mail for de um cliente deste vendedor, um link de acesso está a caminho. Ele funciona uma vez, por 15 minutos.';

  @override
  String get customerSignInEmailInvalid =>
      'Digite um endereço de e-mail válido.';

  @override
  String get customerSignInTooMany =>
      'Muitos pedidos por agora. Aguarde alguns minutos e tente de novo.';

  @override
  String get customerLinkNew => 'Receber um novo link por e-mail';

  @override
  String get settingsCustomerSignIn => 'Página de acesso dos seus clientes';

  @override
  String get settingsCustomerSignInHelp =>
      'Clientes que chegam direto ao Moneta pedem aqui um link para a área de cobrança. Coloque um link para ela no seu site ou app.';

  @override
  String get customerAreaSubscriptions => 'Assinaturas';

  @override
  String get customerAreaNoSubscriptions => 'Nenhuma assinatura ainda.';

  @override
  String get customerAreaBills => 'Cobranças';

  @override
  String get customerAreaNoBills => 'Nenhuma cobrança ainda.';

  @override
  String get customerAreaDetails => 'Dados de cobrança';

  @override
  String get customerAreaCurrencyNote =>
      'Mudar seu país não muda a moeda das suas assinaturas; novas compras seguem o novo país.';

  @override
  String get customerDetailsSaved => 'Seus dados de cobrança foram salvos.';

  @override
  String get subscriptionTrialing => 'Em teste';

  @override
  String get subscriptionActive => 'Ativa';

  @override
  String get subscriptionPastDue => 'Pagamento atrasado';

  @override
  String get subscriptionSuspended => 'Suspensa';

  @override
  String get subscriptionCanceled => 'Cancelada';

  @override
  String customerAreaSeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count assentos',
      one: '1 assento',
    );
    return '$_temp0';
  }

  @override
  String customerAreaCoupon(String code) {
    return 'cupom $code';
  }

  @override
  String customerAreaNextCharge(String date, String amount) {
    return 'Próxima cobrança em $date: $amount';
  }

  @override
  String customerAreaScheduled(String date, String plan) {
    return 'A partir de $date: $plan';
  }

  @override
  String customerAreaCard(String card) {
    return 'Cartão: $card';
  }

  @override
  String customerAreaBackupCard(String card) {
    return 'Cartão reserva: $card';
  }

  @override
  String customerAreaCardDetails(String brand, String last4, String expiry) {
    return '$brand •••• $last4, validade $expiry';
  }

  @override
  String customerAreaBillDue(String date) {
    return 'Vencimento $date';
  }

  @override
  String get billOpen => 'Em aberto';

  @override
  String get billPaid => 'Paga';

  @override
  String get billVoid => 'Anulada';

  @override
  String get paymentPending => 'Pendente';

  @override
  String get paymentSucceeded => 'Aprovado';

  @override
  String get paymentFailed => 'Recusado';

  @override
  String customerAreaRefund(String amount) {
    return 'Reembolso de $amount';
  }

  @override
  String get refundPending => 'Em confirmação';

  @override
  String get refundSucceeded => 'Reembolsado';

  @override
  String get refundFailed => 'Falhou';

  @override
  String receiptNumber(int number) {
    return 'Recibo nº $number';
  }

  @override
  String receiptPaidOn(String date) {
    return 'Pago em $date';
  }

  @override
  String receiptParty(String name, String taxNumber) {
    return '$name · CPF/CNPJ $taxNumber';
  }

  @override
  String receiptLine(String description, int quantity, String amount) {
    return '$description × $quantity: $amount';
  }

  @override
  String receiptTotal(String amount) {
    return 'Total: $amount';
  }

  @override
  String receiptPaidWith(String card) {
    return 'Pago com $card';
  }

  @override
  String get receiptUnavailable =>
      'Não foi possível carregar o recibo. Tente novamente mais tarde.';

  @override
  String get customerChangePlan => 'Mudar plano';

  @override
  String get customerChangePrice => 'Plano';

  @override
  String customerChangeCurrent(String terms) {
    return '$terms (atual)';
  }

  @override
  String get customerChangeSeats => 'Assentos';

  @override
  String get customerChangeNote =>
      'Um preço maior ou mais assentos vale agora, e seu cartão é cobrado pelo resto do período. Um preço menor ou menos assentos vale na próxima renovação.';

  @override
  String get customerChangeConfirm => 'Mudar';

  @override
  String get customerChangeApplied => 'Seu plano mudou.';

  @override
  String customerChangeCharged(String amount) {
    return 'Seu plano mudou, e seu cartão foi cobrado em $amount.';
  }

  @override
  String get customerChangeScheduled =>
      'A mudança vale na sua próxima renovação.';

  @override
  String get customerChangeKept =>
      'Seu plano continua como está, e nenhuma mudança está agendada.';

  @override
  String get customerChangeWaiting =>
      'O pagamento do seu cartão está sendo confirmado; seu plano muda quando ele for.';

  @override
  String get customerChangeDeclined =>
      'Seu cartão foi recusado, então nada mudou. Tente de novo, ou use outro cartão.';

  @override
  String get customerChangeNoCard =>
      'Não há cartão para cobrar esta mudança, então nada mudou.';

  @override
  String get customerChangeQuantity => 'Informe 1 assento ou mais.';

  @override
  String get customerChangePriceUnavailable =>
      'Este plano não pode mais ser escolhido.';

  @override
  String get customerChangeClosed =>
      'Esta assinatura não pode ser mudada agora.';

  @override
  String get customerChangeStillWaiting =>
      'Uma mudança anterior ainda espera o pagamento. Tente de novo em instantes.';

  @override
  String customerAreaEndsOn(String date) {
    return 'Termina em $date';
  }

  @override
  String get customerCancelSubscription => 'Cancelar assinatura';

  @override
  String get customerUndoCancellation => 'Desfazer cancelamento';

  @override
  String get customerCancelTitle => 'Cancelar assinatura?';

  @override
  String customerCancelNote(String date) {
    return 'Cancele no fim do período para continuar usando até $date, ou agora para encerrar hoje.';
  }

  @override
  String get customerCancelSuspendedNote =>
      'Esta assinatura está suspensa, então cancelar a encerra agora.';

  @override
  String get customerCancelKeep => 'Manter assinatura';

  @override
  String get customerCancelAtPeriodEnd => 'No fim do período';

  @override
  String get customerCancelNow => 'Cancelar agora';

  @override
  String customerCanceledAtPeriodEnd(String date) {
    return 'Sua assinatura continua ativa até $date e então termina.';
  }

  @override
  String get customerCanceledNow => 'Sua assinatura foi cancelada.';

  @override
  String get customerCancellationUndone =>
      'O cancelamento foi desfeito: sua assinatura renova.';

  @override
  String get customerCancelAlreadyCanceled =>
      'Esta assinatura já está cancelada.';

  @override
  String get customerCancelNothingToUndo =>
      'Não há cancelamento para desfazer, ou o período já terminou.';

  @override
  String get customerCancelSettling =>
      'Um pagamento está sendo confirmado. Tente de novo em alguns minutos; nada mudou.';

  @override
  String get customerCancelUnavailable =>
      'Não foi possível alterar a assinatura agora. Tente de novo mais tarde.';

  @override
  String get billPageTitle => 'Sua cobrança';

  @override
  String get billPageNotFound =>
      'Este link de pagamento não corresponde a nenhuma cobrança.';

  @override
  String get billPagePaid => 'Esta cobrança está paga. Obrigado!';

  @override
  String get billPageNoLongerPayable =>
      'Esta cobrança não pode mais ser paga: a assinatura foi cancelada. Compre novamente pelo app do vendedor.';

  @override
  String get billPageNotOverdue =>
      'Esta cobrança não está vencida: ela é cobrada no seu cartão automaticamente.';

  @override
  String get billPageSettling =>
      'Um pagamento desta cobrança está sendo confirmado. Tente novamente em alguns minutos.';

  @override
  String get billPageCardCurrencyMismatch =>
      'Um cartão emitido no Brasil paga somente em reais. Use um cartão emitido em outro país.';

  @override
  String billPagePeriod(String start, String end) {
    return 'De $start a $end';
  }

  @override
  String get customerBillPay => 'Pagar';

  @override
  String customerBillPayTitle(String amount) {
    return 'Pagar $amount';
  }

  @override
  String get customerBillPayNewCard => 'Usar um novo cartão';

  @override
  String get customerBillPaid =>
      'A cobrança está paga, e sua assinatura está ativa novamente.';

  @override
  String get customerBillPayWaiting =>
      'Seu pagamento está sendo confirmado. A cobrança aparece como paga assim que for.';

  @override
  String get customerBillPayDeclined =>
      'Seu cartão foi recusado. Tente outro cartão.';

  @override
  String get customerBillPayNeedsDetails =>
      'Seu banco pede que você confirme este cartão. Pague com um novo cartão e digite os dados dele.';

  @override
  String get customerBillPaySettling =>
      'Um pagamento desta cobrança está sendo confirmado. Tente novamente em alguns minutos.';

  @override
  String get customerBillPayRefused =>
      'Esta cobrança não pode ser paga agora. Ela talvez já esteja paga.';

  @override
  String get customerBillPayUnavailable =>
      'Não foi possível pagar a cobrança agora. Tente novamente mais tarde.';

  @override
  String get customerAddCard => 'Adicionar cartão';

  @override
  String get customerChooseMethods => 'Formas de pagamento';

  @override
  String get addCardTitle => 'Adicionar cartão';

  @override
  String get addCardIntro =>
      'Digite seu cartão. Ele fica salvo na empresa de pagamento, que só o cobra quando uma cobrança vence.';

  @override
  String get addCardSave => 'Salvar cartão';

  @override
  String addCardSaved(String card) {
    return '$card foi salvo. Escolha-o como principal ou reserva desta assinatura em Formas de pagamento.';
  }

  @override
  String get addCardProcessing =>
      'Seu cartão está sendo confirmado. Ele aparece em Formas de pagamento assim que for.';

  @override
  String get addCardBack => 'Voltar à sua área de cobrança';

  @override
  String get addCardNotFound => 'Esta assinatura não é sua.';

  @override
  String get addCardCanceled =>
      'Esta assinatura foi cancelada, então suas formas de pagamento não mudam mais.';

  @override
  String get addCardCurrencyMismatch =>
      'Um cartão emitido no Brasil paga somente em reais, então não pode pagar esta assinatura. Use um cartão emitido em outro país.';

  @override
  String get addCardAlreadySaved => 'Este cartão já está salvo.';

  @override
  String chooseMethodsTitle(String product) {
    return 'Formas de pagamento de $product';
  }

  @override
  String get chooseMethodsDefault => 'Cobrado primeiro';

  @override
  String get chooseMethodsBackup => 'Cobrado se o primeiro falhar';

  @override
  String get chooseMethodsNoBackup => 'Sem reserva';

  @override
  String get chooseMethodsSaved => 'As formas de pagamento foram salvas.';

  @override
  String get chooseMethodsSameCard => 'A reserva precisa ser outro cartão.';

  @override
  String get chooseMethodsBrazilianCard =>
      'Um cartão emitido no Brasil paga somente em reais: escolha outro cartão para esta assinatura.';

  @override
  String get chooseMethodsCurrencyNotTaken =>
      'Este cartão não pode pagar na moeda desta assinatura: escolha outro.';

  @override
  String get chooseMethodsUnusable =>
      'Este cartão não pode mais ser cobrado: escolha outro.';

  @override
  String get chooseMethodsUnavailable =>
      'Não foi possível salvar as formas de pagamento agora. Tente novamente mais tarde.';

  @override
  String get customerMethodsTitle => 'Cartões salvos';

  @override
  String get customerMethodsNone => 'Nenhum cartão salvo.';

  @override
  String get customerMethodUnusable => 'Não pode mais ser cobrado';

  @override
  String get customerMethodRemove => 'Remover';

  @override
  String customerMethodRemoveTitle(String card) {
    return 'Remover $card?';
  }

  @override
  String get customerMethodRemoveBody =>
      'Ele deixa de ser cobrado, e a empresa de pagamento também o remove. Uma assinatura cobrada primeiro nele passa a ser cobrada no cartão reserva ou, sem reserva, suas cobranças são enviadas por e-mail para você pagar.';

  @override
  String get customerMethodRemoved => 'O cartão foi removido.';

  @override
  String get customerMethodNotFound => 'Este cartão não está mais salvo.';

  @override
  String get customerMethodRemoveUnavailable =>
      'Não foi possível remover o cartão agora. Tente novamente mais tarde.';

  @override
  String get customersTitle => 'Clientes';

  @override
  String get customersSearch => 'Buscar por e-mail, nome ou referência';

  @override
  String get customersNone => 'Nenhum cliente encontrado.';

  @override
  String get customerErased => 'Cliente apagado';

  @override
  String customerReference(String reference) {
    return 'Referência $reference';
  }

  @override
  String customerSince(String date) {
    return 'Desde $date';
  }

  @override
  String get customerExport => 'Exportar dados';

  @override
  String get customerExported => 'Os dados do cliente foram baixados.';

  @override
  String get customerSubscriptions => 'Assinaturas';

  @override
  String get customerNoSubscriptions => 'Nenhuma assinatura.';

  @override
  String get customerBills => 'Cobranças';

  @override
  String get customerNoBills => 'Nenhuma cobrança.';

  @override
  String get refundPayment => 'Reembolsar';

  @override
  String refundRemaining(String amount) {
    return 'Até $amount pode ser reembolsado.';
  }

  @override
  String refundAmount(String currency) {
    return 'Valor ($currency)';
  }

  @override
  String get refundAmountInvalid =>
      'Informe um valor acima de zero e até o que resta.';

  @override
  String get refundDone => 'O pagamento foi reembolsado.';

  @override
  String get refundProcessing =>
      'A empresa de pagamento está confirmando o reembolso.';

  @override
  String get refundUnavailable =>
      'Não foi possível falar com a empresa de pagamento; nada foi reembolsado. Tente novamente mais tarde.';

  @override
  String get customerErase => 'Apagar dados pessoais';

  @override
  String get customerEraseTitle => 'Apagar os dados pessoais deste cliente?';

  @override
  String get customerEraseBody =>
      'Faça isso apenas a pedido do cliente. As assinaturas dele são canceladas na hora, os cartões salvos removidos, e o nome, e-mail, CPF ou CNPJ e referência apagados. As cobranças, pagamentos, reembolsos e recibos ficam guardados pelo tempo que a lei fiscal exige. Não é possível desfazer.';

  @override
  String get customerErasedDone =>
      'Os dados pessoais do cliente foram apagados.';

  @override
  String customerErasedOn(String date) {
    return 'Dados pessoais apagados em $date.';
  }

  @override
  String sellerSubscriptionPeriodEnds(String date) {
    return 'O período atual termina em $date';
  }

  @override
  String sellerSubscriptionCancelsOn(String date) {
    return 'Cancela em $date';
  }

  @override
  String sellerSubscriptionId(String id) {
    return 'ID $id';
  }

  @override
  String get sellerSubscriptionIdCopied => 'ID da assinatura copiado.';

  @override
  String sellerCancelAtPeriodEnd(String date) {
    return 'No fim do período ($date)';
  }

  @override
  String get sellerCancelAtPeriodEndNote =>
      'O cliente mantém o acesso até lá, e nada mais é cobrado.';

  @override
  String get sellerCancelNow => 'Agora';

  @override
  String get sellerCancelNowNote =>
      'O cliente perde o acesso na hora, e as cobranças em aberto da assinatura são anuladas.';

  @override
  String sellerCancelPendingNote(String date) {
    return 'Esta assinatura já termina em $date. Cancelar agora a encerra hoje.';
  }

  @override
  String sellerCanceledAtPeriodEnd(String date) {
    return 'A assinatura continua ativa até $date e então termina.';
  }

  @override
  String get sellerCanceledNow => 'A assinatura foi cancelada.';

  @override
  String get sellerCancellationUndone =>
      'O cancelamento foi desfeito: a assinatura renova como antes.';

  @override
  String get sellerChangeNote =>
      'Um preço maior ou mais assentos vale na hora: o cartão padrão do cliente é cobrado pelo resto do período, proporcionalmente. Um preço menor ou menos assentos vale na próxima renovação. Um cupom vale a partir da próxima cobrança.';

  @override
  String sellerChangeDropsScheduled(String date) {
    return 'Confirmar o plano e os assentos atuais cancela a mudança agendada para $date.';
  }

  @override
  String sellerChangeRemoveCoupon(String code) {
    return 'Remover o cupom $code';
  }

  @override
  String get sellerChangeApplied => 'A mudança vale a partir de agora.';

  @override
  String sellerChangeCharged(String amount) {
    return 'A mudança vale a partir de agora, e o cartão do cliente foi cobrado em $amount.';
  }

  @override
  String sellerChangeScheduled(String date) {
    return 'A mudança vale a partir da renovação em $date.';
  }

  @override
  String get sellerChangeScheduledUndated =>
      'A mudança vale a partir da próxima renovação.';

  @override
  String get sellerChangeKept =>
      'A assinatura mantém os termos atuais, e nenhuma mudança está agendada.';

  @override
  String get sellerChangeWaiting =>
      'O pagamento no cartão está sendo confirmado; a mudança vale assim que ele for.';

  @override
  String get sellerCouponSet => 'O cupom vale a partir da próxima cobrança.';

  @override
  String get sellerCouponRemoved => 'O cupom foi removido.';

  @override
  String get sellerChangeDeclined =>
      'O cartão do cliente foi recusado, então nada mudou.';

  @override
  String get sellerChangeNoCard =>
      'A assinatura não tem cartão para cobrar esta mudança, então nada mudou. O cliente adiciona um na área do cliente.';

  @override
  String get sellerChangeClosed =>
      'Uma assinatura suspensa ou cancelada não pode ser mudada.';

  @override
  String get changeCouponUnknown => 'Este código de cupom não existe.';

  @override
  String get changeCouponArchived => 'Este cupom está arquivado.';

  @override
  String get changeCouponExpired => 'Este cupom expirou.';

  @override
  String get changeCouponUsedUp => 'Este cupom já foi todo usado.';

  @override
  String get changeCouponNotForProduct =>
      'Este cupom não vale para o produto desta assinatura.';

  @override
  String get changeCouponCurrency =>
      'O valor deste cupom está em outra moeda que não a da assinatura.';

  @override
  String get changeCouponRequired => 'Informe o código do cupom.';

  @override
  String get changeNothing =>
      'Escolha outro plano, outros assentos ou um cupom.';

  @override
  String get reportsTitle => 'Relatórios';

  @override
  String get reportCharged => 'Recebimentos';

  @override
  String get reportByDay => 'Por dia';

  @override
  String get reportByMonth => 'Por mês';

  @override
  String reportPeriod(String from, String to) {
    return '$from – $to';
  }

  @override
  String reportChargedTotals(String charged, String refunded, String kept) {
    return 'Cobrado $charged · Reembolsado $refunded · Mantido $kept';
  }

  @override
  String get reportNothingCharged => 'Nada foi cobrado neste período.';

  @override
  String get reportFailures => 'O que falhou';

  @override
  String get reportFailedPayments => 'Pagamentos que falharam';

  @override
  String get reportNoFailedPayments => 'Nenhum pagamento falhou neste período.';

  @override
  String get reportDeclined => 'Recusado';

  @override
  String get reportCompanyFailed => 'Falha da empresa de pagamento';

  @override
  String get reportTroubled => 'Assinaturas em atraso e suspensas';

  @override
  String get reportNoTroubled =>
      'Nenhuma assinatura está em atraso ou suspensa.';

  @override
  String get reportDue => 'O que vence';

  @override
  String reportDueTotals(String bills, String renewals, String total) {
    return 'Cobranças em aberto $bills · Renovações $renewals · Total $total';
  }

  @override
  String get reportNothingDue => 'Nada vence neste período.';

  @override
  String get reportOpenBill => 'Cobrança em aberto';

  @override
  String reportRenewal(String product) {
    return 'Renovação de $product';
  }

  @override
  String get historyTitle => 'Histórico de alterações';

  @override
  String get historyAllKinds => 'Todos os registros';

  @override
  String get historyEveryone => 'Todos';

  @override
  String get historyAnyTime => 'Qualquer data';

  @override
  String get historyEmpty => 'Nenhuma alteração encontrada.';

  @override
  String get historyMore =>
      'Só as 200 alterações mais recentes são mostradas; refine os filtros para ver as anteriores.';

  @override
  String get historyBefore => 'Antes';

  @override
  String get historyAfter => 'Depois';

  @override
  String get historyActorUnknown => 'Admin da plataforma ou ex-membro';

  @override
  String get historyKindPaymentAccount => 'Conta de pagamento';

  @override
  String get historyKindMember => 'Membro';

  @override
  String get historyKindProduct => 'Produto';

  @override
  String get historyKindPrice => 'Preço';

  @override
  String get historyKindCoupon => 'Cupom';

  @override
  String get historyKindSubscription => 'Assinatura';

  @override
  String get historyKindRefund => 'Reembolso';

  @override
  String get historyKindManualPixPayment => 'Pagamento Pix manual';

  @override
  String get historyKindIntegration => 'App';

  @override
  String get historyKindSettings => 'Configurações';

  @override
  String get historyKindSellerState => 'Suspensão do vendedor';

  @override
  String get disputesTitle => 'Disputas';

  @override
  String get disputesIntro =>
      'Quando um cliente contesta um pagamento no banco, responda na empresa de pagamento antes do prazo. Uma disputa perdida suspende a assinatura paga por esse pagamento.';

  @override
  String get disputesEmpty => 'Nenhum pagamento foi contestado.';

  @override
  String get disputesMore => 'Só as 200 primeiras disputas são mostradas.';

  @override
  String get disputeStateOpen => 'Aguardando resposta';

  @override
  String get disputeStateWon => 'Ganha';

  @override
  String get disputeStateLost => 'Perdida';

  @override
  String disputeSummary(String customer, String amount) {
    return '$customer · $amount';
  }

  @override
  String disputeOpenedOn(String date) {
    return 'Aberta em $date';
  }

  @override
  String disputeAnswerBy(String date) {
    return 'Responda até $date';
  }

  @override
  String get disputeAnswer => 'Responder na empresa';

  @override
  String get disputeNoLink => 'Responda no painel da sua empresa de pagamento.';

  @override
  String get disputeCustomerUnknown => 'Cliente';

  @override
  String get customerPaymentRefund => 'Pedir reembolso';

  @override
  String get customerPaymentAskSeller =>
      'Para receber este pagamento de volta, fale com o vendedor.';

  @override
  String get customerRefundTitle => 'Reembolsar este pagamento?';

  @override
  String get customerRefundBody =>
      'O pagamento inteiro volta para a forma como você pagou. Se ele pagou uma assinatura, sua assinatura termina agora.';

  @override
  String get customerRefundConfirm => 'Reembolsar';

  @override
  String get customerRefundKeep => 'Manter';

  @override
  String get customerRefundDone => 'Seu pagamento foi reembolsado.';

  @override
  String get customerRefundProcessing =>
      'Seu reembolso foi pedido; a empresa de pagamento está confirmando.';

  @override
  String get customerRefundAskSeller =>
      'Este pagamento não é mais reembolsado aqui. Fale com o vendedor.';

  @override
  String get customerRefundDisputed =>
      'Este pagamento está em disputa com seu banco, então não pode ser reembolsado aqui.';

  @override
  String get customerRefundAlready => 'Este pagamento já foi reembolsado.';

  @override
  String get customerRefundSettling =>
      'Um pagamento desta assinatura está sendo confirmado. Tente novamente em alguns minutos.';

  @override
  String get customerRefundDeclined =>
      'A empresa de pagamento recusou este reembolso. Fale com o vendedor.';

  @override
  String get customerRefundUnavailable =>
      'Não foi possível pedir o reembolso agora. Tente novamente mais tarde.';

  @override
  String get publicHomeSkipLink => 'Pular para o conteúdo';

  @override
  String get publicHomeDocumentation => 'Documentação';

  @override
  String get publicHomeReadDocs => 'Ler a documentação';

  @override
  String get publicHomeLanguage => 'Idioma';

  @override
  String get publicHomeAudienceTitle => 'Um sistema para todos na venda';

  @override
  String get publicHomeSellersTitle => 'Para vendedores';

  @override
  String get publicHomeSellersBody =>
      'Conecte a sua própria conta Stripe, monte o seu catálogo de planos e produtos e acompanhe clientes, pagamentos, reembolsos e disputas.';

  @override
  String get publicHomeCustomersTitle => 'Para clientes';

  @override
  String get publicHomeCustomersBody =>
      'Pague no checkout do vendedor e depois gerencie assinaturas, cartões e dados de cobrança na sua área, e peça reembolso em até 7 dias após um pagamento.';

  @override
  String get publicHomeDevelopersTitle => 'Para desenvolvedores';

  @override
  String get publicHomeDevelopersBody =>
      'Abra checkouts e sessões de clientes pelo seu aplicativo com a App API, receba webhooks assinados ou use o pacote ArturRios.Billing.Moneta.';

  @override
  String get publicHomeHowTitle => 'Como funciona';

  @override
  String get publicHomeStep1Title => 'Você recebe um convite';

  @override
  String get publicHomeStep1Body =>
      'A equipe do Moneta convida você a criar o seu vendedor, e você convida a sua equipe como Proprietários, Administradores ou Leitores.';

  @override
  String get publicHomeStep2Title => 'Conecte a sua conta';

  @override
  String get publicHomeStep2Body =>
      'Conecte a sua própria conta Stripe e monte o seu catálogo. O dinheiro vai direto para a sua conta.';

  @override
  String get publicHomeStep3Title => 'Conecte o seu aplicativo';

  @override
  String get publicHomeStep3Body =>
      'O seu aplicativo abre checkouts pela App API, e o Moneta cuida das assinaturas: renovações, novas tentativas, recibos e a área do cliente.';

  @override
  String get publicHomeAccessTitle =>
      'Por convite, gratuito na primeira versão';

  @override
  String get publicHomeAccessBody =>
      'Vendedores entram por convite, e o Moneta não cobra nada na primeira versão: você paga só o que a sua empresa de pagamento cobra. Cartões pela Stripe hoje; Pix e notas fiscais vêm em seguida.';

  @override
  String get publicHomeFooter => '© Artur Rios';

  @override
  String get createAccountTitle => 'Crie sua conta';

  @override
  String get nameLabel => 'Nome';

  @override
  String get confirmPasswordLabel => 'Confirme a senha';

  @override
  String get createAccount => 'Criar conta';

  @override
  String get alreadyHaveAccount => 'Já tenho uma conta';

  @override
  String get passwordsDoNotMatch => 'As senhas não conferem.';

  @override
  String get accountExistsSignIn =>
      'Este endereço já tem uma conta. Entre com ela.';

  @override
  String get invitationCannotCreateAccount =>
      'Este convite não pode mais criar uma conta. Peça um novo.';

  @override
  String get invitationAddressNotAccepted =>
      'O endereço deste convite não pode ter uma conta. Peça um novo convite.';

  @override
  String get forgotPassword => 'Esqueceu sua senha?';

  @override
  String get forgotPasswordTitle => 'Redefina sua senha';

  @override
  String get forgotPasswordIntro =>
      'Informe seu endereço e enviaremos um link para criar uma nova senha.';

  @override
  String get sendResetLink => 'Enviar o link';

  @override
  String get resetLinkSent =>
      'Se o endereço tiver uma conta, um link para redefinir a senha está a caminho.';

  @override
  String get resetPasswordTitle => 'Crie uma nova senha';

  @override
  String get newPasswordLabel => 'Nova senha';

  @override
  String get setPassword => 'Salvar a senha';

  @override
  String get passwordSet => 'Sua senha foi definida. Entre com ela.';

  @override
  String get accountNameRequired => 'O nome é obrigatório.';

  @override
  String get accountNameTooLong => 'O nome deve ter no máximo 200 caracteres.';

  @override
  String get accountPasswordRequired => 'A senha é obrigatória.';

  @override
  String get accountPasswordTooShort =>
      'A senha deve ter pelo menos 8 caracteres.';

  @override
  String get accountCreatedFinishSignIn =>
      'Sua conta foi criada. Conclua a entrada para continuar.';

  @override
  String get resetLinkIncomplete => 'Este link está incompleto. Peça um novo.';

  @override
  String get resetLinkUnusable =>
      'Este link é inválido, expirou ou já foi usado. Peça um novo.';

  @override
  String get askNewResetLink => 'Pedir um novo link';

  @override
  String get tooManyAttempts => 'Muitas tentativas. Tente de novo mais tarde.';
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');
}
