// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Hanya Manager';

  @override
  String get login => 'Connexion';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get name => 'Nom';

  @override
  String get phone => 'Téléphone';

  @override
  String get rememberMe => 'Se souvenir de moi';

  @override
  String get forgotPassword => 'Mot de passe oublié';

  @override
  String get signInWithGoogle => 'Se connecter avec Google';

  @override
  String get signInWithEmail => 'Se connecter avec Email';

  @override
  String get checkingAuthentication => 'Vérification de l\'authentification...';

  @override
  String get logout => 'Déconnexion';

  @override
  String get language => 'Langue';

  @override
  String get or => 'OU';

  @override
  String get profile => 'Profil';

  @override
  String get userType => 'Type d\'utilisateur';

  @override
  String get settings => 'Paramètres';

  @override
  String get appSettings => 'Paramètres de l\'application';

  @override
  String get privacy => 'Confidentialité';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get termsOfService => 'Conditions d\'utilisation';

  @override
  String get appInformation => 'Informations sur l\'application';

  @override
  String get version => 'Version';

  @override
  String get checkForUpdates => 'Vérifier les mises à jour';

  @override
  String get aboutApp => 'À propos de l\'application';

  @override
  String get aboutDescription => 'L\'application Gestionnaire vous donne une supervision complète de toute la plateforme de livraison. Approuvez les utilisateurs, surveillez les performances, configurez les paramètres système et gérez les coupons — le tout depuis un tableau de bord d\'administration puissant.';

  @override
  String get features => 'Fonctionnalités';

  @override
  String get userAuthentication => 'Gestion des utilisateurs';

  @override
  String get userAuthenticationDescription => 'Approuver les livreurs, restaurants, magasins et opérateurs, et gérer les suspensions de comptes';

  @override
  String get multiLanguageSupport => 'Analyses et rapports';

  @override
  String get multiLanguageSupportDescription => 'Suivre les revenus, les tendances des commandes et les performances de la plateforme via des tableaux de bord détaillés';

  @override
  String get secureStorage => 'Paramètres système';

  @override
  String get secureStorageDescription => 'Configurer les frais de livraison, les taux de commission et les règles opérationnelles de la plateforme';

  @override
  String get googleSignIn => 'Coupons';

  @override
  String get googleSignInDescription => 'Créer des coupons, fixer leurs limites et les zones où ils s’appliquent';

  @override
  String get contactUs => 'Nous contacter';

  @override
  String copyright(String year) {
    return '© $year Hanya Manager. Tous droits réservés.';
  }

  @override
  String get website => 'Site web';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get changeEmail => 'Changer l\'email';

  @override
  String get updateProfile => 'Mettre à jour le profil';

  @override
  String get main => 'Principal';

  @override
  String get refresh => 'Actualiser';

  @override
  String get total => 'Total';

  @override
  String get deliveryFee => 'Frais de livraison';

  @override
  String get confirmed => 'Confirmé';

  @override
  String get statistics => 'Statistiques';

  @override
  String get statisticsMoney => 'Argent';

  @override
  String get statisticsOrders => 'Commandes';

  @override
  String get ordersPlaced => 'Commandes';

  @override
  String get ordersPendingVerification => 'En attente de vérification';

  @override
  String get ordersAcceptedByOperator => 'Acceptées par l\'opérateur';

  @override
  String get ordersAcceptedByRestaurant => 'Acceptées par le restaurant ou le magasin';

  @override
  String get ordersRejectedByOperator => 'Rejetées par l\'opérateur';

  @override
  String get ordersRejectedByRestaurant => 'Rejetées par le restaurant ou le magasin';

  @override
  String get ordersAcceptedByDriver => 'Acceptées par le livreur';

  @override
  String get ordersCancelled => 'Annulées';

  @override
  String get noUserDataAvailable => 'Aucune donnée utilisateur disponible';

  @override
  String get user => 'Utilisateur';

  @override
  String get delivered => 'Livré';

  @override
  String get resetPassword => 'Réinitialiser le mot de passe';

  @override
  String get resetYourPassword => 'Réinitialiser votre mot de passe';

  @override
  String get enterEmailDescription => 'Entrez votre adresse email et nous vous enverrons un code OTP pour réinitialiser votre mot de passe.';

  @override
  String get emailAddress => 'Adresse email';

  @override
  String get sendOtp => 'Envoyer OTP';

  @override
  String get enterOtpCode => 'Entrez le code OTP';

  @override
  String get enterOtpDescription => 'Entrez le code OTP à 6 chiffres envoyé à votre email\nIl sera vérifié automatiquement une fois terminé';

  @override
  String get setNewPassword => 'Définir un nouveau mot de passe';

  @override
  String get enterNewPasswordDescription => 'Entrez votre nouveau mot de passe ci-dessous';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get confirmNewPassword => 'Confirmer le mot de passe';

  @override
  String get resendOtp => 'Renvoyer OTP';

  @override
  String get verifyEmail => 'Vérifier l\'email';

  @override
  String get enterOtp => 'Entrez le code OTP';

  @override
  String get otpSentTo => 'Code OTP envoyé à';

  @override
  String get verifyOtp => 'Vérifier le code OTP';

  @override
  String get confirmEmailChange => 'Confirmer le changement d\'email';

  @override
  String resendIn(int seconds) {
    return 'Vous pouvez renvoyer OTP dans ${seconds}s';
  }

  @override
  String get emailNotVerified => 'E-mail non vérifié';

  @override
  String get emailVerificationRequired => 'Veuillez vérifier votre adresse e-mail avant d\'accéder à cette ressource. Un code de vérification (OTP) a été envoyé à votre adresse e-mail. Veuillez vérifier votre boîte de réception et entrer le code à 6 chiffres pour vérifier votre e-mail.';

  @override
  String get resendVerificationEmail => 'Renvoyer la vérification';

  @override
  String get checkStatus => 'Vérifier le statut';

  @override
  String get checkStatusDescription => 'Appuyez sur \"Vérifier le statut\" pour voir si votre compte a été approuvé';

  @override
  String get initializing => 'Initialisation...';

  @override
  String get initializationFailed => 'Échec de l\'initialisation';

  @override
  String get checkingInternet => 'Vérification de la connexion Internet...';

  @override
  String get noInternetConnection => 'Pas de connexion Internet';

  @override
  String get noInternetDescription => 'Veuillez vérifier votre connexion Internet et réessayer.';

  @override
  String get retry => 'Réessayer';

  @override
  String get updateRequired => 'Mise à jour requise';

  @override
  String get updateRequiredDescription => 'Une nouvelle version de l\'application est disponible. Veuillez mettre à jour pour continuer à utiliser l\'application.';

  @override
  String get minimumRequiredVersion => 'Version minimale requise';

  @override
  String get latestAvailableVersion => 'Dernière version disponible';

  @override
  String get updateNow => 'Mettre à jour maintenant';

  @override
  String get updateIsRequired => 'La mise à jour est requise pour continuer';

  @override
  String get yourCurrentVersion => 'Votre version actuelle';

  @override
  String get updateAvailable => 'Une mise à jour est disponible. Veuillez mettre à jour pour continuer à utiliser l\'application.';

  @override
  String get updateAvailableOptional => 'Une nouvelle version est disponible. Mettez à jour pour obtenir les dernières fonctionnalités.';

  @override
  String get appUpToDate => 'Votre application est à jour!';

  @override
  String get accountStatus => 'Statut du compte';

  @override
  String get areYouSureLogout => 'Êtes-vous sûr de vouloir vous déconnecter ?';

  @override
  String get cancel => 'Annuler';

  @override
  String get theme => 'Thème';

  @override
  String get light => 'Clair';

  @override
  String get dark => 'Sombre';

  @override
  String get system => 'Système';

  @override
  String get pleaseEnterEmail => 'Veuillez entrer votre e-mail';

  @override
  String get pleaseEnterValidEmail => 'Veuillez entrer un e-mail valide';

  @override
  String get pleaseEnterPassword => 'Veuillez entrer votre mot de passe';

  @override
  String get passwordMinLength => 'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get newEmailAddress => 'Nouvelle adresse e-mail';

  @override
  String get currentPassword => 'Mot de passe actuel';

  @override
  String get newEmailMustBeDifferent => 'La nouvelle adresse e-mail doit être différente de l\'adresse e-mail actuelle';

  @override
  String get day => 'jour';

  @override
  String get month => 'Mois';

  @override
  String get year => 'Année';

  @override
  String get dateRange => 'Plage de dates';

  @override
  String get from => 'De';

  @override
  String get to => 'À';

  @override
  String get selectDate => 'Sélectionner la date';

  @override
  String get errorLoadingStatistics => 'Erreur lors du chargement des statistiques';

  @override
  String get noStatisticsAvailable => 'Aucune statistique disponible';

  @override
  String get overview => 'Aperçu';

  @override
  String get totalOrders => 'Total des commandes';

  @override
  String get accepted => 'Accepté';

  @override
  String get pending => 'En attente';

  @override
  String get rejected => 'Rejeté';

  @override
  String get performanceMetrics => 'Métriques de performance';

  @override
  String get acceptedOrdersSuccessRateGood => 'Un taux de succès élevé signifie que vous acceptez des commandes que vous pouvez honorer de manière fiable.';

  @override
  String get acceptedOrdersSuccessRateBad => 'Un taux de succès faible indique des problèmes - vérifiez votre capacité.';

  @override
  String get acceptedOrdersFailureRateGood => 'Un faible taux d\'échec montre une gestion fiable des commandes.';

  @override
  String get acceptedOrdersFailureRateBad => 'Un taux d\'échec élevé nuit à la réputation - analysez pourquoi les commandes échouent.';

  @override
  String get averageRespondingTimeGood => 'Des temps de réponse rapides mènent à une meilleure satisfaction client et plus de commandes acceptées.';

  @override
  String get averageRespondingTimeBad => 'Des temps de réponse lents peuvent entraîner des annulations et des clients mécontents.';

  @override
  String get whenGood => 'Quand c\'est bien';

  @override
  String get whenBad => 'Quand c\'est mauvais';

  @override
  String get close => 'Fermeture';

  @override
  String get all => 'Tout';

  @override
  String get second => 'seconde';

  @override
  String get seconds => 'secondes';

  @override
  String get minute => 'minute';

  @override
  String get hour => 'heure';

  @override
  String get errorGeneric => 'Une erreur s\'est produite. Veuillez réessayer.';

  @override
  String get errorNetworkTimeout => 'La demande a expiré. Veuillez vérifier votre connexion Internet et réessayer.';

  @override
  String get errorConnectionError => 'Impossible de se connecter au serveur. Veuillez vérifier votre connexion Internet et vous assurer que le serveur fonctionne.';

  @override
  String get errorRequestCancelled => 'La demande a été annulée. Veuillez réessayer.';

  @override
  String get errorNetworkGeneric => 'Une erreur réseau s\'est produite. Veuillez vérifier votre connexion Internet et réessayer.';

  @override
  String get errorInvalidRequest => 'Demande invalide. Veuillez vérifier vos entrées et réessayer.';

  @override
  String get errorSessionExpired => 'Votre session a expiré. Veuillez vous reconnecter.';

  @override
  String get errorNoPermission => 'Vous n\'avez pas la permission d\'effectuer cette action.';

  @override
  String get errorNotFound => 'La ressource demandée est introuvable.';

  @override
  String get errorConflict => 'Cette action entre en conflit avec l\'état actuel. Veuillez actualiser et réessayer.';

  @override
  String get errorValidation => 'Erreur de validation. Veuillez vérifier vos entrées.';

  @override
  String get errorTooManyRequests => 'Trop de demandes. Veuillez attendre un moment et réessayer.';

  @override
  String get errorServerUnavailable => 'Service temporairement indisponible. Veuillez réessayer plus tard.';

  @override
  String get errorServerGeneric => 'Une erreur serveur s\'est produite. Veuillez réessayer plus tard.';

  @override
  String get errorDatabaseLocal => 'Impossible d\'enregistrer les données localement. Veuillez réessayer.';

  @override
  String get errorCacheLoad => 'Impossible de charger les données en cache. Veuillez actualiser.';

  @override
  String get errorAuthFailed => 'L\'authentification a échoué. Veuillez vérifier vos identifiants et réessayer.';

  @override
  String get errorInvalidCredentials => 'E-mail ou mot de passe invalide. Veuillez vérifier vos identifiants et réessayer.';

  @override
  String get errorAuthRequired => 'Authentification requise. Veuillez vous reconnecter.';

  @override
  String get errorSignInCancelled => 'La connexion a été annulée.';

  @override
  String get errorServerMaintenance => 'Service temporairement indisponible pour maintenance. Veuillez réessayer plus tard.';

  @override
  String get errorDatabaseServer => 'Une erreur de base de données s\'est produite. Veuillez réessayer plus tard.';

  @override
  String get customer => 'Client';

  @override
  String get restaurant => 'Restaurant';

  @override
  String get store => 'Magasin';

  @override
  String storeNamed(String name) {
    return 'Magasin · $name';
  }

  @override
  String get description => 'Description';

  @override
  String get isOpen => 'Est ouvert';

  @override
  String get notes => 'Notes';

  @override
  String get rejectionReason => 'Raison';

  @override
  String get confirm => 'Confirmer';

  @override
  String get loadMore => 'Charger plus';

  @override
  String get drivers => 'Livreurs';

  @override
  String get call => 'Appeler';

  @override
  String get currentPasswordRequired => 'Le mot de passe actuel est requis';

  @override
  String get newPasswordRequired => 'Le nouveau mot de passe est requis';

  @override
  String get passwordMinLength8 => 'Le mot de passe doit contenir au moins 8 caractères';

  @override
  String get passwordComplexity => 'Le mot de passe doit contenir une majuscule, une minuscule, un chiffre et un symbole';

  @override
  String get pleaseConfirmNewPassword => 'Veuillez confirmer votre nouveau mot de passe';

  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deleteAccountConfirmation => 'Êtes-vous sûr de vouloir supprimer votre compte ? Cette action est irréversible et toutes vos données seront définitivement supprimées.\n\nVous devrez vérifier votre identité avec un code OTP envoyé à votre adresse e-mail.';

  @override
  String get continueButton => 'Continuer';

  @override
  String errorOpeningUrl(String error) {
    return 'Erreur lors de l\'ouverture de l\'URL : $error';
  }

  @override
  String get emailVerifiedSuccessfully => 'E-mail vérifié avec succès';

  @override
  String get failedToVerifyEmailOtp => 'Échec de la vérification de l\'OTP de l\'e-mail';

  @override
  String get requestTimeoutCheckConnection => 'Délai d\'attente de la requête dépassé. Veuillez vérifier votre connexion Internet et réessayer.';

  @override
  String get cannotConnectToServer => 'Impossible de se connecter au serveur. Veuillez vérifier votre connexion Internet.';

  @override
  String get verificationOtpSentSuccessfully => 'OTP de vérification envoyé avec succès. Veuillez vérifier votre e-mail.';

  @override
  String get failedToResendVerificationOtp => 'Échec de la réenvoi de l\'OTP de vérification';

  @override
  String get emailChangeOtpSentSuccessfully => 'OTP de changement d\'e-mail envoyé avec succès. Veuillez vérifier votre nouvel e-mail.';

  @override
  String get pleaseEnterValid6DigitOtp => 'Veuillez entrer un OTP valide à 6 chiffres';

  @override
  String get urlNotAvailable => 'URL non disponible. Veuillez réessayer plus tard.';

  @override
  String get closed => 'Fermé';

  @override
  String get sunday => 'Dimanche';

  @override
  String get open => 'Ouverture';

  @override
  String get unsavedChanges => 'Modifications non enregistrées';

  @override
  String get unsavedChangesMessage => 'Vous avez des modifications non enregistrées. Voulez-vous les enregistrer ou les annuler?';

  @override
  String get save => 'Enregistrer';

  @override
  String get discard => 'Ignorer';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get search => 'Rechercher';

  @override
  String get active => 'Actif';

  @override
  String get edit => 'Modifier';

  @override
  String get delete => 'Supprimer';

  @override
  String get selected => 'Sélectionné';

  @override
  String get remove => 'Retirer';

  @override
  String get isActive => 'Est actif';

  @override
  String get clearFilters => 'Effacer les filtres';

  @override
  String get bank => 'Banque';

  @override
  String get errorLoadingData => 'Erreur de chargement des données';

  @override
  String get noDataAvailable => 'Aucune donnée disponible';

  @override
  String get amount => 'Montant';

  @override
  String get driver => 'Livreur';

  @override
  String get transactions => 'Transactions';

  @override
  String get bankArchive => 'Archives bancaires';

  @override
  String get approvedBy => 'Approuvé par';

  @override
  String get transactionType => 'Type';

  @override
  String get selectDriver => 'Sélectionner un livreur';

  @override
  String get date => 'Date';

  @override
  String get status => 'Statut';

  @override
  String get receivables => 'Créances';

  @override
  String get payables => 'Dettes';

  @override
  String get receivablesAndPayables => 'Créances et dettes';

  @override
  String get newTransaction => 'Nouvelle transaction';

  @override
  String get transactionsHistory => 'Historique des transactions';

  @override
  String get performance => 'Performance';

  @override
  String get allTime => 'Tout le temps';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get thisWeek => 'Cette semaine';

  @override
  String get thisMonth => 'Ce mois';

  @override
  String get thisYear => 'Cette année';

  @override
  String get responseSpeed => 'Vitesse de réponse';

  @override
  String get responseSpeedDescription => 'Temps pour accepter ou rejeter';

  @override
  String get preparationSpeed => 'Vitesse de préparation';

  @override
  String get preparationSpeedDescription => 'Temps pour préparer les commandes';

  @override
  String get decisionQuality => 'Qualité des décisions';

  @override
  String get decisionQualityDescription => 'Taux de commandes terminées vs acceptées';

  @override
  String get poorDecisions => 'Mauvaises décisions';

  @override
  String get poorDecisionsDescription => 'Taux d\'annulation après acceptation';

  @override
  String get totalDebt => 'Dette totale';

  @override
  String get systemDebt => 'Dette système';

  @override
  String get systemDebtDescription => 'Montant dû au gestionnaire du système pour les frais de livraison';

  @override
  String get restaurantDebts => 'Dettes des restaurants et magasins';

  @override
  String get restaurantCredits => 'Restaurants et magasins';

  @override
  String get recordPayment => 'Enregistrer le paiement';

  @override
  String get recordSystemPayment => 'Enregistrer le paiement système';

  @override
  String get noDebts => 'Aucune dette en cours';

  @override
  String get confirmedAt => 'Confirmé le';

  @override
  String get invalidAmount => 'Montant invalide';

  @override
  String get noTransactionsFound => 'Aucune transaction trouvée';

  @override
  String get paymentType => 'Type de paiement';

  @override
  String get selectRestaurant => 'Sélectionner un restaurant';

  @override
  String get selectStore => 'Sélectionner un magasin';

  @override
  String get paymentDate => 'Date de paiement';

  @override
  String get totalCredits => 'Total des Crédits';

  @override
  String get overpay => 'Paiement excédentaire';

  @override
  String get pickupSpeed => 'Vitesse de récupération';

  @override
  String get pickupSpeedDescription => 'Temps entre la préparation et la récupération';

  @override
  String get completionRate => 'Taux de réalisation';

  @override
  String get cancellationRate => 'Taux d\'annulation';

  @override
  String get cancellationRateDescription => 'Pourcentage de commandes acceptées qui ont été annulées';

  @override
  String get ok => 'OK';

  @override
  String get understood => 'Compris';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get wrongApp => 'Mauvaise application';

  @override
  String get accountNotFound => 'Compte non trouvé';

  @override
  String get accountNotFoundMessage => 'Aucun compte gestionnaire n\'utilise cet e-mail. Les comptes gestionnaires sont créés par l\'équipe de la plateforme, pas dans l\'application.';

  @override
  String get loginFailed => 'Échec de la connexion';

  @override
  String get invalidCredentialsMessage => 'L\'e-mail ou le mot de passe que vous avez entré est incorrect. Veuillez vérifier vos identifiants et réessayer.';

  @override
  String get userManagement => 'Gestion des utilisateurs';

  @override
  String get errorLoadingUsers => 'Erreur de chargement des utilisateurs';

  @override
  String get noUsersFound => 'Aucun utilisateur trouvé';

  @override
  String get noUsersMatchFilters => 'Aucun utilisateur ne correspond à vos filtres';

  @override
  String get noUsersInSystem => 'Aucun utilisateur dans le système';

  @override
  String get userApprovedSuccessfully => 'Utilisateur approuvé avec succès';

  @override
  String get userRejectedSuccessfully => 'Utilisateur rejeté avec succès';

  @override
  String get userSuspendedSuccessfully => 'Utilisateur suspendu avec succès';

  @override
  String get userActivatedSuccessfully => 'Utilisateur activé avec succès';

  @override
  String get changeStatus => 'Changer le statut';

  @override
  String get pendingApproval => 'En attente d\'approbation';

  @override
  String get suspended => 'Suspendu';

  @override
  String get operator => 'Opérateur';

  @override
  String get manager => 'Gestionnaire';

  @override
  String get filters => 'Filtres';

  @override
  String get clear => 'Effacer';

  @override
  String get allRoles => 'Tous les rôles';

  @override
  String get allStatuses => 'Tous les statuts';

  @override
  String get rejectUser => 'Rejeter l\'utilisateur';

  @override
  String rejectingUser(String userName) {
    return 'Rejet en cours: $userName';
  }

  @override
  String get rejectionReasonLabel => 'Motif du rejet *';

  @override
  String get enterRejectionReason => 'Entrez le motif du rejet...';

  @override
  String get minimumCharacters => 'Minimum 10 caractères';

  @override
  String get rejectionReasonRequired => 'Le motif du rejet est obligatoire';

  @override
  String get reasonMinimum10Characters => 'Le motif doit contenir au moins 10 caractères';

  @override
  String get suspendUser => 'Suspendre l\'utilisateur';

  @override
  String suspendingUser(String userName) {
    return 'Suspension en cours: $userName';
  }

  @override
  String get suspensionReasonLabel => 'Motif de suspension *';

  @override
  String get enterSuspensionReason => 'Entrez le motif de suspension...';

  @override
  String get suspensionReasonRequired => 'Le motif de suspension est obligatoire';

  @override
  String get searchUsers => 'Nom, e-mail ou téléphone';

  @override
  String get coupons => 'Coupons';

  @override
  String get restaurantCoupons => 'Coupons des restaurants et magasins';

  @override
  String get deliveryCoupons => 'Coupons de livraison';

  @override
  String get draft => 'Brouillon';

  @override
  String get disabled => 'Désactivé';

  @override
  String get newDeliveryCoupon => 'Nouveau coupon de livraison';

  @override
  String get newCoupon => 'Nouveau coupon';

  @override
  String get noDeliveryCouponsYet => 'Aucun coupon de livraison pour le moment';

  @override
  String get noCouponsYet => 'Aucun coupon pour le moment';

  @override
  String get createFirstDeliveryCoupon => 'Créez votre premier coupon de livraison!';

  @override
  String get createFirstCoupon => 'Créez votre premier coupon pour attirer plus de clients!';

  @override
  String get off => 'REMISE';

  @override
  String get discount => 'Remise';

  @override
  String get valid => 'Valide';

  @override
  String get uses => 'Utilisations';

  @override
  String get minOrder => 'Commande minimale';

  @override
  String get dzd => 'DZD';

  @override
  String get expired => 'Expiré';

  @override
  String get globalAllRestaurants => 'Global (tous les restaurants et magasins)';

  @override
  String get issuer => 'Émetteur: ';

  @override
  String get discardChanges => 'Ignorer les modifications?';

  @override
  String get editCoupon => 'Modifier le coupon';

  @override
  String get update => 'Mettre à jour';

  @override
  String get create => 'Créer';

  @override
  String get couponCode => 'Code du coupon';

  @override
  String get couponCodeHint => 'ex. SUMMER20';

  @override
  String get pleaseEnterCouponCode => 'Veuillez saisir un code de coupon';

  @override
  String get codeMinLength => 'Le code doit contenir au moins 3 caractères';

  @override
  String get type => 'Type';

  @override
  String get percentage => 'Pourcentage';

  @override
  String get fixedAmount => 'Montant fixe';

  @override
  String get value => 'Valeur';

  @override
  String get required => 'Requis';

  @override
  String get min1 => 'Min 1';

  @override
  String get max100Percent => 'Max 100%';

  @override
  String get discountAppliesTo => 'Réduction applicable à';

  @override
  String get orderSubtotal => 'Sous-total de la commande';

  @override
  String get validityPeriod => 'Période de validité';

  @override
  String get startDate => 'Date de début';

  @override
  String get endDate => 'Date de fin';

  @override
  String get restaurantOptional => 'Restaurant ou magasin (Optionnel)';

  @override
  String get couponZonesOptional => 'Zones de coupon (Optionnel)';

  @override
  String get manageZones => 'Gérer les zones';

  @override
  String get usageLimitsOptional => 'Limites d\'utilisation (Optionnel)';

  @override
  String get totalUses => 'Utilisations totales';

  @override
  String get perCustomer => 'Par client';

  @override
  String get orderConstraintsOptional => 'Contraintes de commande (Optionnel)';

  @override
  String get minOrderDzd => 'Commande min (DZD)';

  @override
  String get maxDiscountDzd => 'Remise max (DZD)';

  @override
  String get singleDishOnly => 'Un seul plat';

  @override
  String get singleDishOnlyHint => 'Uniquement pour une commande d\'un seul plat, en un exemplaire';

  @override
  String get descriptionOptional => 'Description (Optionnel)';

  @override
  String get internalNoteHint => 'Note interne sur ce coupon...';

  @override
  String get noCouponZonesAvailable => 'Aucune zone de coupon disponible. Créez des zones pour restreindre la disponibilité du coupon.';

  @override
  String get selectZonesInfo => 'Sélectionner les zones (s\'applique à tous si aucune sélection)';

  @override
  String get noRestaurantsAvailable => 'Aucun restaurant ni magasin disponible. Ce coupon sera global.';

  @override
  String get selectedRestaurant => 'Restaurant sélectionné';

  @override
  String get allRestaurantsGlobal => 'Tous les restaurants et magasins (Global)';

  @override
  String get kmRadius => 'km de rayon';

  @override
  String get couponZones => 'Zones de coupon';

  @override
  String get addZone => 'Ajouter une zone';

  @override
  String get success => 'Succès!';

  @override
  String get errorOccurred => 'Une erreur s\'est produite';

  @override
  String get noCouponZonesYet => 'Aucune zone de coupon pour le moment';

  @override
  String get createZonesToRestrict => 'Créez des zones pour restreindre les coupons\\nà des zones spécifiques';

  @override
  String get createZone => 'Créer une zone';

  @override
  String get editZone => 'Modifier la zone';

  @override
  String get zoneNameRequired => 'Nom de la zone *';

  @override
  String get zoneNameHint => 'ex. Centre-ville';

  @override
  String get optionalDescription => 'Description optionnelle';

  @override
  String get latitudeHint => 'ex. 36.7538';

  @override
  String get longitudeHint => 'ex. 3.0588';

  @override
  String get radiusKm => 'Rayon (km)';

  @override
  String get radiusHint => 'ex. 5.0';

  @override
  String get km => 'km';

  @override
  String get zoneNameIsRequired => 'Le nom de la zone est requis';

  @override
  String get deleteZone => 'Supprimer la zone';

  @override
  String deleteZoneConfirmation(Object zoneName) {
    return 'Êtes-vous sûr de vouloir supprimer \"$zoneName\"?';
  }

  @override
  String get currency => 'DZD';

  @override
  String get revenueOverview => 'Aperçu';

  @override
  String get totalRevenue => 'Revenu total';

  @override
  String get subtotalRevenue => 'Plats et produits';

  @override
  String get deliveryFeesCollected => 'Frais de livraison';

  @override
  String get platformEarnings => 'Revenus';

  @override
  String get platformRevenue => 'Revenu de la plateforme';

  @override
  String get platformShort => 'Plateforme';

  @override
  String get driverEarnings => 'Gains du livreur';

  @override
  String get driversShort => 'Livreurs';

  @override
  String get restaurantEarnings => 'Gains des restaurants';

  @override
  String get restaurantsShort => 'Restaurants et magasins';

  @override
  String get totalRevenueDesc => 'Montant total payé par les clients pour toutes les commandes livrées : les plats, les produits et les frais de livraison.';

  @override
  String get subtotalRevenueDesc => 'Le total des plats et des produits de toutes les commandes livrées, hors frais de livraison.';

  @override
  String get deliveryFeesDesc => 'Total des frais de livraison facturés aux clients sur toutes les commandes livrées.';

  @override
  String get platformRevenueDesc => 'La commission de la plateforme : un pourcentage prélevé sur les commandes des restaurants et magasins et sur les frais de livraison des livreurs.';

  @override
  String get driversRevenueDesc => 'Ce que les livreurs conservent réellement : frais de livraison collectés moins la commission de la plateforme sur les livraisons.';

  @override
  String get restaurantsRevenueDesc => 'Ce que les restaurants et magasins conservent réellement : les revenus de leurs commandes moins la commission de la plateforme.';

  @override
  String get restaurantEarningsSection => 'Gains';

  @override
  String get restaurantNetEarnings => 'Gains nets';

  @override
  String get driverEarningsSection => 'Gains';

  @override
  String get driverNetEarnings => 'Gains nets';

  @override
  String get averageOrderValueDesc => 'Montant total moyen (plats ou produits + livraison) par commande livrée dans la période sélectionnée.';

  @override
  String get orderMetrics => 'Métriques des commandes';

  @override
  String get averageOrderValue => 'Valeur moyenne des commandes';

  @override
  String get statisticsRatings => 'Évaluations';

  @override
  String get statisticsPerformance => 'Performance';

  @override
  String get deliveryPerformance => 'Performance de livraison';

  @override
  String get totalDeliveries => 'Total des livraisons';

  @override
  String get completedDeliveries => 'Livraisons complétées';

  @override
  String get cancelledDeliveries => 'Livraisons annulées';

  @override
  String get onTimeRate => 'Taux de ponctualité';

  @override
  String get avgDeliveryTime => 'Temps moy. de livraison';

  @override
  String get fastestDelivery => 'Livraison la plus rapide';

  @override
  String get slowestDelivery => 'Livraison la plus lente';

  @override
  String get totalDeliveriesDesc => 'Nombre total de commandes de livraison sur la période sélectionnée.';

  @override
  String get completedDeliveriesDesc => 'Commandes livrées avec succès au client.';

  @override
  String get cancelledDeliveriesDesc => 'Commandes annulées après avoir été acceptées.';

  @override
  String get completionRateDesc => 'Pourcentage des commandes acceptées qui ont été livrées avec succès.';

  @override
  String get avgDeliveryTimeDesc => 'Temps moyen en minutes entre la prise en charge et la livraison.';

  @override
  String get onTimeRateDesc => 'Pourcentage de livraisons effectuées dans le délai cible.';

  @override
  String get fastestDeliveryDesc => 'Le temps de livraison le plus court enregistré sur la période.';

  @override
  String get slowestDeliveryDesc => 'Le temps de livraison le plus long enregistré sur la période.';

  @override
  String get minutesAbbr => 'min';

  @override
  String get averageRating => 'Note moyenne';

  @override
  String get totalRatings => 'Total des évaluations';

  @override
  String get ratingDistribution => 'Distribution des notes';

  @override
  String get foodQualityRating => 'Qualité des aliments';

  @override
  String get restaurantServiceRating => 'Service du restaurant';

  @override
  String get deliverySpeedRating => 'Vitesse de livraison';

  @override
  String get reorderRate => 'Taux de récommande';

  @override
  String get recommendRate => 'Taux de recommandation';

  @override
  String get outOf5 => 'sur 5';

  @override
  String get restaurantsTab => 'Restaurants et magasins';

  @override
  String get reviews => 'avis';

  @override
  String get noRatingsYet => 'Aucune note pour l\'instant';

  @override
  String get driversTab => 'Livreurs';

  @override
  String get dashboard => 'Paramètres de la plateforme';

  @override
  String get failedToLoadSettings => 'Impossible de charger les paramètres';

  @override
  String get noSettingsFound => 'Aucun paramètre trouvé';

  @override
  String get settingUpdatedSuccessfully => 'Paramètre mis à jour';

  @override
  String get emptyInParentheses => '(vide)';

  @override
  String get newValue => 'Nouvelle valeur';

  @override
  String get invalidRouteArguments => 'Arguments de navigation invalides';

  @override
  String get invalidAppVersionArgument => 'Information de version invalide';

  @override
  String get globalCoupons => 'Coupons globaux';

  @override
  String get enterVerificationCode => 'Entrer le code de vérification';

  @override
  String weSentVerificationCodeTo(Object email) {
    return 'Nous avons envoyé un code de vérification à $email';
  }

  @override
  String get confirmAccountDeletionCodeMessage => 'Veuillez entrer le code pour confirmer la suppression du compte. Cette action est irréversible.';

  @override
  String get unableToCheckForUpdates => 'Impossible de vérifier les mises à jour. Veuillez réessayer plus tard.';

  @override
  String get accountPendingApprovalMessage => 'Votre compte est en attente d\'approbation par un gestionnaire. Veuillez attendre qu\'un gestionnaire examine et approuve votre compte avant de pouvoir accéder au système. Vous serez notifié une fois votre compte approuvé.';

  @override
  String get accountSuspendedMessage => 'Votre compte a été suspendu. Veuillez contacter le support pour obtenir de l\'aide.';

  @override
  String get accountRejectedMessage => 'Votre compte a été rejeté. Veuillez contacter le support pour plus d\'informations.';

  @override
  String balanceForPeriod(String period) {
    return '(Solde : $period)';
  }

  @override
  String get updateLinkUnavailable => 'La mise à jour ne peut pas être ouverte sur cet appareil. Contactez-nous pour obtenir la nouvelle version.';

  @override
  String get pageNotFound => 'Page introuvable';

  @override
  String get accountApprovedRedirectingMessage => 'Votre compte a été approuvé ! Redirection...';

  @override
  String get accountPendingApproval => 'Compte en attente d\'approbation';

  @override
  String get accountPendingApprovalFallbackMessage => 'Votre compte est en attente d\'approbation par un gestionnaire. Veuillez patienter jusqu\'à ce qu\'un gestionnaire examine et approuve votre compte avant de pouvoir accéder au système.';

  @override
  String get accountRejected => 'Compte rejeté';

  @override
  String get accountSuspended => 'Compte suspendu';

  @override
  String get appFailedToInitializeProperly => 'L\'application n\'a pas pu démarrer correctement.';

  @override
  String get pleaseConfirmYourPassword => 'Veuillez confirmer votre mot de passe';

  @override
  String get nameIsRequired => 'Le nom est requis';

  @override
  String get nameTooShort => 'Le nom doit contenir au moins 2 caractères';

  @override
  String get phoneTooShort => 'Le numéro doit contenir au moins 10 chiffres';

  @override
  String usesUnlimited(int count) {
    return '$count (illimité)';
  }

  @override
  String get finalTotalGlobal => 'Total final (global)';

  @override
  String zonesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zones sélectionnées',
      one: '1 zone sélectionnée',
    );
    return '$_temp0';
  }

  @override
  String get settingSystemManagerOrderPercentageName => 'Commission sur les commandes';

  @override
  String get settingSystemManagerOrderPercentageRole => 'La part de la plateforme sur le sous-total des plats';

  @override
  String get settingSystemManagerOrderPercentageHelp => 'Le pourcentage du sous-total des plats de chaque commande que la plateforme garde comme commission. Par exemple, 10 signifie que la plateforme gagne 10 DZD pour chaque tranche de 100 DZD de plats commandés. Quand une commande est livrée, la banque l\'enregistre comme due par le restaurant à la plateforme (le livreur doit au restaurant tout le sous-total des plats). Un restaurant qui a son propre taux (Commissions des restaurants, sur cette page) paie celui-là à la place.';

  @override
  String get settingSystemManagerDeliveryFeePercentageName => 'Part des frais de livraison';

  @override
  String get settingSystemManagerDeliveryFeePercentageRole => 'La part de la plateforme sur chaque frais de livraison';

  @override
  String get settingSystemManagerDeliveryFeePercentageHelp => 'Le pourcentage des frais de livraison qui revient à la plateforme ; le livreur garde le reste. Par exemple, avec 30, la plateforme garde 30 % de chaque frais de livraison et le livreur 70 %. La banque l\'applique chaque fois qu\'une commande est livrée. Un livreur qui a son propre taux (Commissions des livreurs, sur cette page) paie celui-là à la place.';

  @override
  String get settingContactEmailName => 'E-mail du support';

  @override
  String get settingContactEmailRole => 'Affiché dans toutes les applications';

  @override
  String get settingContactEmailHelp => 'Affiché avec les autres coordonnées sur les pages Contact et À propos de toutes les applications (client, livreur, restaurant, opérateur). Modifiez-le dès que l\'adresse du support change, pour que les utilisateurs écrivent toujours à la bonne adresse.';

  @override
  String get settingContactPhoneName => 'Téléphone du support';

  @override
  String get settingContactPhoneRole => 'Affiché dans toutes les applications';

  @override
  String get settingContactPhoneHelp => 'Affiché sur la page Contact de toutes les applications. Les applications le lisent sur le serveur : une modification ici les atteint toutes aussitôt, sans nouvelle version.';

  @override
  String get settingContactWebsiteName => 'Site web';

  @override
  String get settingContactWebsiteRole => 'Affiché dans toutes les applications';

  @override
  String get settingContactWebsiteHelp => 'L\'adresse du site web de votre plateforme, affichée sur les pages À propos et Contact de toutes les applications et ouverte dans le navigateur du téléphone quand on la touche.';

  @override
  String get settingContactAddressName => 'Adresse postale';

  @override
  String get settingContactAddressRole => 'L\'adresse de la société';

  @override
  String get settingContactAddressHelp => 'L\'adresse officielle de votre société. Elle figure dans la partie contact des pages Politique de confidentialité et Conditions d\'utilisation (dans toutes les langues) et est envoyée aux applications avec les autres coordonnées. Laissez-la vide pour masquer la ligne d\'adresse.';

  @override
  String get settingMinimumDeliveryFeeName => 'Frais de livraison minimum';

  @override
  String get settingMinimumDeliveryFeeRole => 'Le moins qu\'une livraison coûte';

  @override
  String get settingMinimumDeliveryFeeHelp => 'Le moins qu\'un client paie jamais pour une livraison, aussi proche que soit le restaurant. Par exemple, 50 signifie qu\'une commande à 300 mètres coûte quand même 50 DZD de livraison. Mettez 0 pour n\'avoir aucun minimum : le résultat du calcul est utilisé tel quel.';

  @override
  String get settingMaximumDeliveryFeeName => 'Frais de livraison maximum';

  @override
  String get settingMaximumDeliveryFeeRole => 'Le plus qu\'une livraison coûte';

  @override
  String get settingMaximumDeliveryFeeHelp => 'Le plus qu\'un client peut payer pour une livraison, aussi loin que soit le restaurant. Par exemple, 500 signifie qu\'une commande à 20 km ne coûte jamais plus de 500 DZD de livraison. Mettez 0 pour n\'avoir aucun maximum : le résultat du calcul est utilisé tel quel.';

  @override
  String get settingMaxDriverConcurrentOrdersName => 'Commandes par livreur à la fois';

  @override
  String get settingMaxDriverConcurrentOrdersRole => 'Le plus de commandes en cours par livreur';

  @override
  String get settingMaxDriverConcurrentOrdersHelp => 'Le plus grand nombre de commandes en cours qu\'un livreur peut avoir en même temps. Une fois ce nombre atteint, aucune nouvelle commande ne lui est proposée tant qu\'il n\'en a pas livré ou rendu une. Augmentez-le aux heures de pointe ; baissez-le pour garder des livraisons courtes.';

  @override
  String get settingFixedDeliveryFeeName => 'Frais de livraison fixes';

  @override
  String get settingFixedDeliveryFeeRole => 'La part fixe de chaque frais de livraison';

  @override
  String get settingFixedDeliveryFeeHelp => 'Un montant fixe compris dans chaque frais de livraison, quelle que soit la distance : frais = frais fixes + (prix par mètre × distance en mètres), puis arrondis et gardés entre le minimum et le maximum. L\'augmenter augmente ce que chaque client paie pour la livraison.';

  @override
  String get settingPricePerMeterName => 'Prix par mètre';

  @override
  String get settingPricePerMeterRole => 'La part de la distance dans les frais de livraison';

  @override
  String get settingPricePerMeterHelp => 'Ce que chaque mètre de route entre le restaurant et l\'adresse de livraison ajoute aux frais. Par exemple, 0,02 DZD par mètre signifie qu\'un trajet de 5 km ajoute 100 DZD aux frais fixes. La distance par la route vient de Mapbox ou d\'OpenRouteService. Aux heures d\'un créneau activé (Frais de livraison selon l\'heure), c\'est le prix du créneau qui s\'applique.';

  @override
  String get settingMaxDeliveryDistanceKmName => 'Distance de livraison maximale';

  @override
  String get settingMaxDeliveryDistanceKmRole => 'Jusqu\'où une livraison peut aller';

  @override
  String get settingMaxDeliveryDistanceKmHelp => 'Une commande dont l\'adresse de livraison est à plus de ce nombre de kilomètres du restaurant est refusée au moment où elle est passée. Cela évite aux livreurs des trajets trop longs et garde des délais prévisibles. Augmentez-le ou baissez-le pour élargir ou réduire votre zone de service.';

  @override
  String get settingAverageCitySpeedKmhName => 'Vitesse en ville';

  @override
  String get settingAverageCitySpeedKmhRole => 'Pour la durée de livraison sans itinéraire';

  @override
  String get settingAverageCitySpeedKmhHelp => 'Quand ni Mapbox ni OpenRouteService ne répondent, la distance est mesurée à vol d\'oiseau et cette vitesse donne le temps de livraison dans les rues de la ville. Une valeur habituelle est de 25 à 40 km/h, pour la circulation et les arrêts.';

  @override
  String get settingAverageHighwaySpeedKmhName => 'Vitesse sur route';

  @override
  String get settingAverageHighwaySpeedKmhRole => 'Pour la partie longue d\'un tel trajet';

  @override
  String get settingAverageHighwaySpeedKmhHelp => 'Utilisée avec la vitesse en ville dans cette estimation à vol d\'oiseau : au-delà de la distance ville-route, le reste du trajet est compté à cette vitesse plus élevée. Une valeur habituelle est de 80 à 120 km/h.';

  @override
  String get settingCityHighwayTransitionKmName => 'Distance ville-route';

  @override
  String get settingCityHighwayTransitionKmRole => 'Là où s\'arrête la vitesse en ville';

  @override
  String get settingCityHighwayTransitionKmHelp => 'Dans cette estimation à vol d\'oiseau, un trajet plus court que cette distance est compté entièrement à la vitesse en ville ; les kilomètres au-delà, à la vitesse sur route. Par exemple, 5 signifie les 5 premiers km à la vitesse en ville et le reste à la vitesse sur route.';

  @override
  String get settingCurrencyName => 'Devise';

  @override
  String get settingCurrencyRole => 'Le code de la devise de la plateforme';

  @override
  String get settingCurrencyHelp => 'Le code ISO 4217 de la devise de tous les montants de la plateforme : totaux des commandes, frais de livraison, gains, notifications. Par exemple, « DZD » pour le dinar algérien. Le serveur l\'écrit après les montants et l\'envoie à toutes les applications.';

  @override
  String get settingBirthdayGiftEnabledName => 'Offrir la commande d\'anniversaire';

  @override
  String get settingBirthdayGiftEnabledRole => 'Une fois par an, jusqu\'au plafond';

  @override
  String get settingBirthdayGiftEnabledHelp => 'Quand il est activé, un client qui commande le jour de son anniversaire voit cette commande offerte, jusqu\'au plafond du cadeau, une fois par an. Quand il est désactivé, il n\'y a pas de cadeau d\'anniversaire. Cela active ou désactive la promotion sans toucher au code.';

  @override
  String get settingBirthdayGiftCapName => 'Plafond du cadeau';

  @override
  String get settingBirthdayGiftCapRole => 'Le plus qu\'un cadeau d\'anniversaire couvre';

  @override
  String get settingBirthdayGiftCapHelp => 'Le plus qu\'un cadeau d\'anniversaire couvre, dans la devise de la plateforme. Par exemple, avec un plafond de 500, une commande d\'anniversaire de 700 DZD est réduite de 500 DZD. Cela garde le cadeau raisonnable sur les grosses commandes.';

  @override
  String get settingCustomerRestaurantRadiusKmName => 'Rayon de recherche des restaurants et magasins';

  @override
  String get settingCustomerRestaurantRadiusKmRole => 'Les restaurants et magasins qu\'un client voit';

  @override
  String get settingCustomerRestaurantRadiusKmHelp => 'Un client voit les restaurants situés à moins de ce nombre de kilomètres de lui. Un rayon plus grand offre plus de choix, mais peut montrer des restaurants trop loin pour livrer à temps.';

  @override
  String get settingCustomerRestaurantPrefilterRadiusKmName => 'Rayon du pré-filtre de recherche';

  @override
  String get settingCustomerRestaurantPrefilterRadiusKmRole => 'Un premier tri, plus rapide, des restaurants et magasins';

  @override
  String get settingCustomerRestaurantPrefilterRadiusKmHelp => 'Avant le calcul exact de la distance, la base de données ne garde que les restaurants dans ce rayon plus large, ce qui est plus rapide. Il doit être au moins égal au rayon de recherche des restaurants : plus petit, il écarterait des restaurants proches ; beaucoup plus grand, il ne fait que ralentir la recherche.';

  @override
  String get settingPrivacyPolicyUrlName => 'Lien de la politique de confidentialité';

  @override
  String get settingPrivacyPolicyUrlRole => 'Affiché dans toutes les applications';

  @override
  String get settingPrivacyPolicyUrlHelp => 'Ouvert dans le navigateur du téléphone quand on touche « Politique de confidentialité » dans n\'importe quelle application. Modifiez-le ici dès que vous publiez une nouvelle version : aucune mise à jour des applications n\'est nécessaire.';

  @override
  String get settingTermsOfServiceUrlName => 'Lien des conditions d\'utilisation';

  @override
  String get settingTermsOfServiceUrlRole => 'Affiché dans toutes les applications';

  @override
  String get settingTermsOfServiceUrlHelp => 'Ouvert dans le navigateur du téléphone quand on touche « Conditions d\'utilisation » dans n\'importe quelle application. Modifiez-le ici dès que vous révisez vos conditions : aucune mise à jour des applications n\'est nécessaire.';

  @override
  String get settingMinOrderSchedulingMinutesName => 'Délai de programmation';

  @override
  String get settingMinOrderSchedulingMinutesRole => 'Combien de temps à l\'avance une commande est programmée';

  @override
  String get settingMinOrderSchedulingMinutesHelp => 'Un client qui programme une commande doit choisir une heure au moins ce nombre de minutes plus tard. Par exemple, 30 signifie qu\'aucune commande ne peut être programmée dans les 30 prochaines minutes. Cela laisse aux restaurants et aux livreurs le temps de se préparer.';

  @override
  String get settingNumberOfOrdersToBeTrustedName => 'Commandes pour devenir client de confiance';

  @override
  String get settingNumberOfOrdersToBeTrustedRole => 'Quand un opérateur cesse de vérifier les commandes d\'un client';

  @override
  String get settingNumberOfOrdersToBeTrustedHelp => 'Les commandes d\'un nouveau client sont vérifiées par un opérateur avant d\'arriver au restaurant. Dès qu\'un client compte ce nombre de commandes livrées, il devient « de confiance » et ses commandes suivantes vont directement au restaurant. Baissez-le pour faire confiance plus tôt ; augmentez-le pour vérifier davantage.';

  @override
  String get settingOperatorSeesCustomerNamesName => 'Les opérateurs voient le nom des clients';

  @override
  String get settingOperatorSeesCustomerNamesRole => 'Si les opérateurs lisent le nom du client sur les commandes et les alertes';

  @override
  String get settingOperatorSeesCustomerNamesHelp => 'Les livreurs et les restaurants ne voient jamais le nom du client. Les opérateurs le voient tant que ce réglage est activé, sur les commandes à vérifier, les commandes problématiques et leurs alertes. Désactivé, les opérateurs voient le numéro sans le nom.';

  @override
  String get settingRestaurantCustomerPhoneName => 'Téléphone du client pour les restaurants et magasins';

  @override
  String get settingRestaurantCustomerPhoneRole => 'Quand les restaurants et les magasins lisent le numéro de téléphone du client sur une commande';

  @override
  String get settingRestaurantCustomerPhoneHelp => 'En cours uniquement : le restaurant ou le magasin voit le numéro d\'une commande jusqu\'à sa livraison, son refus ou son annulation, mais plus après. Toujours : aussi ensuite, dans ses archives. Jamais : à aucun moment, en livraison, à emporter comme sur place. Rien ne change pour les livreurs ni pour les opérateurs.';

  @override
  String get settingRestaurantCustomerPhoneInProgress => 'En cours uniquement';

  @override
  String get settingRestaurantCustomerPhoneAlways => 'Toujours';

  @override
  String get settingRestaurantCustomerPhoneNever => 'Jamais';

  @override
  String get settingOtpValidityMinutesName => 'Validité des codes';

  @override
  String get settingOtpValidityMinutesRole => 'Combien de temps un code reçu par e-mail fonctionne';

  @override
  String get settingOtpValidityMinutesHelp => 'Des codes sont envoyés par e-mail pour réinitialiser un mot de passe, vérifier ou changer une adresse e-mail et confirmer la suppression d\'un compte. Un code fonctionne ce nombre de minutes après son envoi, et l\'e-mail le dit. Plus court est plus sûr ; plus long ménage les boîtes lentes.';

  @override
  String get settingOtpResendWaitSecondsName => 'Attente avant un nouveau code';

  @override
  String get settingOtpResendWaitSecondsRole => 'Entre deux codes envoyés par e-mail';

  @override
  String get settingOtpResendWaitSecondsHelp => 'Après l\'envoi d\'un code, un nouveau ne peut être demandé qu\'après ce nombre de secondes ; les applications affichent le compte à rebours. Cela limite les e-mails envoyés à une même adresse.';

  @override
  String get settingMaxSavedAddressesName => 'Adresses enregistrées par client';

  @override
  String get settingMaxSavedAddressesRole => 'Combien d\'adresses un client garde';

  @override
  String get settingMaxSavedAddressesHelp => 'Le plus grand nombre d\'adresses de livraison qu\'un client peut garder dans l\'application. Une de plus est refusée avec un message.';

  @override
  String get settingMaxItemsPerOrderName => 'Plats par commande';

  @override
  String get settingMaxItemsPerOrderRole => 'Plats différents dans une commande';

  @override
  String get settingMaxItemsPerOrderHelp => 'Une commande avec plus de plats différents que ce nombre est refusée. Cela garde une commande à ce qu\'une cuisine et un livreur peuvent gérer à la fois. Tant que le poids d\'une commande est limité, cela ne vaut que pour les commandes à emporter et sur place.';

  @override
  String get settingMaxItemsPerShopOrderName => 'Produits par commande (magasins)';

  @override
  String get settingMaxItemsPerShopOrderRole => 'Produits différents dans une commande à un magasin';

  @override
  String get settingMaxItemsPerShopOrderHelp => 'Une commande à un magasin avec plus de produits différents que ce nombre est refusée. Les magasins ont leur propre limite, car les courses comptent plus de lignes qu\'un repas. Tant que le poids d\'une commande est limité, cela ne vaut que pour les retraits en magasin.';

  @override
  String get settingMaxQuantityPerItemName => 'Portions par plat';

  @override
  String get settingMaxQuantityPerItemRole => 'Portions d\'un même plat dans une commande';

  @override
  String get settingMaxQuantityPerItemHelp => 'La plus grande quantité d\'un même plat qu\'un client peut commander. Une quantité plus grande est refusée avec un message. Tant que le poids d\'une commande est limité, cela ne vaut que pour les commandes à emporter et sur place.';

  @override
  String get settingMaxQuantityPerShopItemName => 'Quantité par produit (magasins)';

  @override
  String get settingMaxQuantityPerShopItemRole => 'Quantité d\'un même produit dans une commande à un magasin';

  @override
  String get settingMaxQuantityPerShopItemHelp => 'La plus grande quantité d\'un même produit qu\'un client peut commander à un magasin. Pour un produit vendu au poids, elle compte les portions : 50 × 500 g font 25 kg. Une quantité plus grande est refusée avec un message. Tant que le poids d\'une commande est limité, cela ne vaut que pour les retraits en magasin.';

  @override
  String get settingAmountRoundingStepName => 'Pas d\'arrondi';

  @override
  String get settingAmountRoundingStepRole => 'Arrondi des frais de livraison';

  @override
  String get settingAmountRoundingStepHelp => 'Les frais de livraison sont arrondis au-dessus, à un multiple de ce montant. Avec 5, des frais de 162 DZD deviennent 165. Mettez 1 pour ne plus les arrondir. Les remises des coupons ne sont jamais arrondies : seul le montant payé par le client est arrondi aux 5 DZD supérieurs, quel que soit ce réglage.';

  @override
  String get settingLoyaltyCouponValidityDaysName => 'Validité des coupons de fidélité';

  @override
  String get settingLoyaltyCouponValidityDaysRole => 'Combien de temps un coupon de fidélité peut servir';

  @override
  String get settingLoyaltyCouponValidityDaysHelp => 'Un coupon obtenu avec des points de fidélité peut servir pendant ce nombre de jours. L\'application client l\'indique avant que les points soient dépensés.';

  @override
  String get settingDefaultDeliveryTimeMinutesName => 'Délai de livraison par défaut';

  @override
  String get settingDefaultDeliveryTimeMinutesRole => 'Quand l\'itinéraire est inconnu';

  @override
  String get settingDefaultDeliveryTimeMinutesHelp => 'Quand l\'itinéraire jusqu\'à un client ne peut pas être calculé (pas encore de position, ou pas de service d\'itinéraire), ce nombre de minutes est affiché et utilisé comme délai de livraison.';

  @override
  String get settingRouteCacheMinutesName => 'Durée de conservation d\'une distance';

  @override
  String get settingRouteCacheMinutesRole => 'Combien de temps une distance calculée est réutilisée';

  @override
  String get settingRouteCacheMinutesHelp => 'La distance routière entre un restaurant et un lieu de livraison est gardée ce nombre de minutes au lieu d\'être redemandée. Les frais facturés sont alors ceux affichés, et moins de demandes d\'itinéraire sont faites. Ne le baissez que si les routes changent très souvent.';

  @override
  String get settingMaxRouteLookupsPerDayName => 'Maximum par jour';

  @override
  String get settingMaxRouteLookupsPerDayRole => 'Le plus de distances routières demandées à Mapbox en un jour';

  @override
  String get settingMaxRouteLookupsPerDayHelp => 'Chaque restaurant affiché à un nouvel endroit demande à Mapbox sa distance routière, que Mapbox facture au-delà de son quota mensuel gratuit. Une fois ce nombre atteint dans la journée, OpenRouteService (gratuit) ou une ligne droite répond jusqu\'à minuit, comme quand Mapbox est en panne ; les frais affichés restent les frais facturés. 0 ne demande jamais à Mapbox.';

  @override
  String get settingMaxRouteLookupsPerCustomerPerDayName => 'Maximum par client et par jour';

  @override
  String get settingMaxRouteLookupsPerCustomerPerDayRole => 'Le plus de distances routières qu\'un client peut faire demander à Mapbox en un jour';

  @override
  String get settingMaxRouteLookupsPerCustomerPerDayHelp => 'Compté par compte, et par adresse réseau pour les visiteurs sans compte (les visiteurs qui partagent une adresse le partagent). Au-delà, ce client seul voit des distances approximatives jusqu\'à minuit ; les autres ne sont pas touchés. 0 ne demande jamais à Mapbox.';

  @override
  String get settingNoDriverAlertMinutesName => 'Temps avant chaque alerte aux opérateurs';

  @override
  String get settingNoDriverAlertMinutesRole => 'Temps qu\'une commande attend un livreur avant l\'alerte aux opérateurs, puis entre deux rappels';

  @override
  String get settingNoDriverAlertMinutesHelp => 'Une commande, préparée ou non, peut attendre sans personne pour la prendre. Après ce délai, les opérateurs reçoivent une alerte urgente et la trouvent parmi leurs commandes problématiques, avec les numéros du client et du restaurant, pour la proposer de nouveau ou l\'annuler. Si le client vient d\'ajouter un montant aux frais de livraison, les livreurs ont d\'abord leur délai pour répondre. Si tous les livreurs ont refusé et que le client ne peut plus rien ajouter, les opérateurs sont alertés aussitôt. Tant qu\'elle attend, ils reçoivent un rappel chaque fois que ce délai passe. Le serveur vérifie toutes les 5 minutes : une alerte peut arriver jusqu\'à 5 minutes plus tard. La proposer de nouveau fait repartir les minutes de ce moment.';

  @override
  String get settingMaxArrivalNoticesName => 'Avis d\'arrivée par commande';

  @override
  String get settingMaxArrivalNoticesRole => 'Combien de fois un livreur à la porte peut prévenir le client';

  @override
  String get settingMaxArrivalNoticesHelp => 'Sur une commande en route, le bouton « Je suis arrivé » du livreur compte ses avis : 0/3, puis 1/3, et ainsi de suite. Chaque appui envoie une notification au client ; le premier marque aussi la commande comme arrivée. Une fois ce nombre atteint, le bouton est désactivé et le livreur peut toujours appeler le client. Augmentez-le si les clients manquent souvent les premiers avis ; baissez-le pour leur épargner des alertes répétées.';

  @override
  String get settingDriverBonusEnabledName => 'Bonus des livreurs';

  @override
  String get settingDriverBonusEnabledRole => 'Les opérateurs peuvent ajouter un bonus, payé par la plateforme, en renvoyant une commande qu\'aucun livreur ne prend';

  @override
  String get settingDriverBonusEnabledHelp => 'Quand chaque livreur refuse une commande, ou qu\'aucun ne la prend à temps, l\'opérateur qui la renvoie peut ajouter un bonus pour le livreur, dans les limites ci-dessous. Le client paie le même prix et la part du restaurant ne change pas : la plateforme paie le bonus, sur l\'argent que le livreur aurait gardé pour elle, ou le lui doit. Le livreur le voit dans ce qu\'il gagne. Un bonus accordé n\'est jamais réduit ; une commande refusée ou annulée le rend aux limites du jour.';

  @override
  String get settingDriverBonusMaxPerOrderName => 'Maximum par commande';

  @override
  String get settingDriverBonusMaxPerOrderRole => 'Le bonus le plus élevé qu\'une commande peut recevoir, tous ses renvois compris';

  @override
  String get settingDriverBonusMaxPerOrderHelp => 'L\'opérateur saisit le bonus total de la commande, qui ne peut jamais dépasser ce montant. 0 n\'autorise aucun bonus.';

  @override
  String get settingDriverBonusMaxPerOperatorPerDayName => 'Maximum par opérateur et par jour';

  @override
  String get settingDriverBonusMaxPerOperatorPerDayRole => 'Ce qu\'un opérateur peut accorder en bonus en une journée';

  @override
  String get settingDriverBonusMaxPerOperatorPerDayHelp => 'Compté sur la journée locale, depuis minuit. Seul ce que l\'opérateur ajoute compte : passer un bonus de 40 à 70 compte 30. 0 n\'autorise aucun bonus.';

  @override
  String get settingDriverBonusMaxPerDayName => 'Maximum par jour, tous les opérateurs';

  @override
  String get settingDriverBonusMaxPerDayRole => 'Ce que tous les opérateurs ensemble peuvent accorder en bonus en une journée';

  @override
  String get settingDriverBonusMaxPerDayHelp => 'Compté sur la journée locale, depuis minuit, pour tous les opérateurs ensemble : le coût d\'une journée pour la plateforme reste connu. 0 n\'autorise aucun bonus.';

  @override
  String get settingMapDefaultLatitudeName => 'Centre de la carte : latitude';

  @override
  String get settingMapDefaultLatitudeRole => 'Là où s\'ouvre la carte des applications';

  @override
  String get settingMapDefaultLatitudeHelp => 'Quand quelqu\'un ouvre la carte pour choisir un lieu et qu\'aucune position n\'est encore connue, la carte s\'ouvre ici. Réglez-la, avec la longitude, sur le centre de votre zone de service. Une valeur entre -90 et 90.';

  @override
  String get settingMapDefaultLongitudeName => 'Centre de la carte : longitude';

  @override
  String get settingMapDefaultLongitudeRole => 'Là où s\'ouvre la carte des applications';

  @override
  String get settingMapDefaultLongitudeHelp => 'La longitude qui va avec la latitude du centre de la carte : le centre de votre zone de service. Une valeur entre -180 et 180.';

  @override
  String get settingAppMapboxAccessTokenName => 'Jeton des cartes (Mapbox)';

  @override
  String get settingAppMapboxAccessTokenRole => 'Dessine les cartes des applications';

  @override
  String get settingAppMapboxAccessTokenHelp => 'Le jeton public Mapbox (il commence par « pk. ») avec lequel les applications client, livreur, restaurant et gestionnaire dessinent leurs cartes. Les applications le lisent sur le serveur : le remplacer ici ne demande aucune nouvelle version. Un jeton secret (« sk. ») est refusé : celui-ci est remis à toutes les applications. Les clés avec lesquelles le serveur mesure les distances routières ne sont pas ici : ce sont des secrets, gardés dans le fichier .env du serveur.';

  @override
  String get settingLocalTimezoneName => 'Fuseau horaire';

  @override
  String get settingLocalTimezoneRole => 'Des horaires d\'ouverture des restaurants et magasins';

  @override
  String get settingLocalTimezoneHelp => 'Les restaurants saisissent leurs horaires en heure locale, par exemple de 11:00 à 23:00. C\'est le fuseau horaire dans lequel ces horaires sont lus quand la plateforme décide si un restaurant est ouvert. Utilisez un nom standard comme « Africa/Algiers » ; tout autre est refusé.';

  @override
  String get settingBestSellerCountName => 'Meilleures ventes par restaurant ou magasin';

  @override
  String get settingBestSellerCountRole => 'Combien de plats ont le badge';

  @override
  String get settingBestSellerCountHelp => 'Dans l\'application client, les plats les plus commandés d\'un restaurant portent un badge « Meilleure vente ». C\'est le nombre de ses plats qui l\'obtiennent : ceux des commandes livrées les plus nombreuses. Mettez 0 pour n\'afficher aucun badge.';

  @override
  String get settingBestSellerDaysName => 'Période des meilleures ventes';

  @override
  String get settingBestSellerDaysRole => 'Les jours que le badge prend en compte';

  @override
  String get settingBestSellerDaysHelp => 'Seules les commandes livrées au cours de ce nombre de jours passés comptent pour le badge, qui suit ainsi ce que les clients commandent aujourd\'hui. Par exemple, 30 signifie le dernier mois de commandes livrées.';

  @override
  String get settingBestSellerMinOrdersName => 'Commandes pour une meilleure vente';

  @override
  String get settingBestSellerMinOrdersRole => 'Le minimum qu\'un plat doit atteindre pour le badge';

  @override
  String get settingBestSellerMinOrdersHelp => 'Un plat n\'obtient le badge que s\'il figure dans au moins ce nombre de commandes livrées pendant cette période. Un nouveau restaurant avec peu de commandes n\'affiche aucun badge tant que ses plats n\'atteignent pas ce nombre.';

  @override
  String get settingLoyaltyEnabledName => 'Les clients gagnent des points';

  @override
  String get settingLoyaltyEnabledRole => 'À chaque commande livrée, à échanger contre des coupons';

  @override
  String get settingLoyaltyEnabledHelp => 'Quand ils sont activés, les clients gagnent des points à chaque commande livrée et peuvent les échanger contre des coupons de réduction. Quand ils sont désactivés, aucun point n\'est gagné ni échangé ; les soldes déjà acquis sont gardés. Cela suspend le programme de fidélité sans rien perdre.';

  @override
  String get settingLoyaltyEarnRateName => 'Points gagnés par DZD';

  @override
  String get settingLoyaltyEarnRateRole => 'Ce qu\'une commande rapporte';

  @override
  String get settingLoyaltyEarnRateHelp => 'Les points de fidélité qu\'un client reçoit pour chaque dinar payé pour une commande livrée (son total, livraison comprise, après remises). Par exemple, 0,1 signifie qu\'une commande de 1000 DZD rapporte 100 points. Un taux plus élevé rend le programme plus généreux ; un taux plus bas coûte moins à la plateforme.';

  @override
  String get settingLoyaltyRedeemRateName => 'Valeur d\'un point';

  @override
  String get settingLoyaltyRedeemRateRole => 'Quand un client l\'échange contre un coupon';

  @override
  String get settingLoyaltyRedeemRateHelp => 'Ce que vaut un point de fidélité quand un client l\'échange contre un coupon. Par exemple, 0,5 signifie que 200 points font un coupon de 100 DZD. Cela fixe le coût réel du programme : plus bas protège les marges, plus haut incite davantage les clients à échanger leurs points.';

  @override
  String get settingLoyaltyMinRedeemPointsName => 'Points minimum à échanger';

  @override
  String get settingLoyaltyMinRedeemPointsRole => 'Le moins qu\'un client échange en une fois';

  @override
  String get settingLoyaltyMinRedeemPointsHelp => 'Un client ne peut pas échanger moins de points que cela en une fois. Un plancher (par exemple 100 points) évite les coupons minuscules et laisse les clients accumuler d\'abord un vrai solde.';

  @override
  String get settingLoyaltyTiersName => 'Paliers d\'échange';

  @override
  String get settingLoyaltyTiersRole => 'Les montants de points qu\'un client peut échanger';

  @override
  String get settingLoyaltyTiersHelp => 'Les montants exacts de points qu\'un client peut échanger en une fois : des nombres entiers séparés par des virgules, par exemple 100, 500, 1000, 2000. L\'application client ne propose que ceux-là. Chacun devrait valoir au moins le minimum de points à échanger.';

  @override
  String get settingMaxCouponsPerCategoryName => 'Coupons d\'un même type par commande';

  @override
  String get settingMaxCouponsPerCategoryRole => 'Cumul de coupons du même type';

  @override
  String get settingMaxCouponsPerCategoryHelp => 'Le plus grand nombre de coupons d\'un même type (restaurant, livraison ou global) qu\'une commande peut utiliser. Avec 1, un client ne peut pas mettre deux coupons de restaurant sur une commande. Les coupons de fidélité comptent comme coupons de restaurant. Augmentez-le pour permettre de cumuler des coupons du même type.';

  @override
  String get settingMaxCouponCategoriesName => 'Types de coupon par commande';

  @override
  String get settingMaxCouponCategoriesRole => 'Combinaison de types de coupon différents';

  @override
  String get settingMaxCouponCategoriesHelp => 'Le plus grand nombre de types de coupon différents (restaurant, livraison, global) qu\'une commande peut utiliser ensemble. Par exemple, 2 signifie qu\'une commande peut combiner au plus deux types, comme un coupon de restaurant et un coupon de livraison. Avec 3, les trois peuvent être utilisés ensemble.';

  @override
  String confirmPaymentReceived(String amount, String payer) {
    return 'Avez-vous reçu $amount de $payer ?';
  }

  @override
  String get paymentRecordedNotice => 'Paiement enregistré';

  @override
  String get refusedAt => 'Refusé le';

  @override
  String get paymentWaitingForAnswer => 'Un paiement envoyé depuis leur application attend votre réponse dans l\'historique des transactions : il n\'est pas encore compté.';

  @override
  String get reasonLoyaltyCouponCredit => 'Crédit de coupon fidélité';

  @override
  String get reject => 'Rejeter';

  @override
  String paymentNote(String note) {
    return 'Note : $note';
  }

  @override
  String paymentAnswer(String note) {
    return 'Réponse : $note';
  }

  @override
  String get paymentConfirmedNotice => 'Paiement confirmé';

  @override
  String get paymentRefusedNotice => 'Paiement refusé';

  @override
  String get refusePaymentTitle => 'Refuser ce paiement ?';

  @override
  String get refusePaymentReasonHint => 'Pourquoi ? (ex. non reçu)';

  @override
  String get confirmPaymentReceivedTitle => 'Paiement reçu ?';

  @override
  String get creditDetails => 'Détails de la créance';

  @override
  String get debtDetails => 'Détails de la dette';

  @override
  String get orderSettlements => 'Règlements des commandes';

  @override
  String get cashTransactions => 'Paiements en espèces';

  @override
  String get noTransactionsInPeriod => 'Aucune opération sur cette période';

  @override
  String get receivedPayment => 'Paiement reçu';

  @override
  String get sentPayment => 'Paiement envoyé';

  @override
  String get totalOrderSettlements => 'Total des règlements';

  @override
  String get totalCashOutgoing => 'Total des paiements envoyés';

  @override
  String get totalCashIncoming => 'Total des paiements reçus';

  @override
  String get netBalance => 'Solde net';

  @override
  String get paidTowardsOrders => 'Déjà payé sur ces commandes';

  @override
  String get cashPaidInTheseDays => 'Espèces versées ces jours-là';

  @override
  String get cashReceivedInTheseDays => 'Espèces reçues ces jours-là';

  @override
  String get reasonOvercharge => 'Trop-payé';

  @override
  String get reasonOrderSettlement => 'Règlement de commande';

  @override
  String get reasonCouponCredit => 'Crédit de coupon';

  @override
  String get reasonGlobalCouponCredit => 'Crédit de coupon global';

  @override
  String get reasonBirthdayCredit => 'Crédit cadeau d\'anniversaire';

  @override
  String get deliveryAreas => 'Zones de livraison';

  @override
  String get deliveryAreasHelp => 'Les clients ne peuvent commander qu\'à une adresse située dans une zone activée.';

  @override
  String get noDeliveryAreasYet => 'Aucune zone de livraison : aucun client ne peut commander.';

  @override
  String get addDeliveryArea => 'Ajouter une zone de livraison';

  @override
  String get editDeliveryArea => 'Modifier la zone de livraison';

  @override
  String get deliveryAreaOn => 'Activée : les clients peuvent y commander';

  @override
  String get deliveryAreaOff => 'Désactivée : aucun client ne peut y commander';

  @override
  String get deleteDeliveryArea => 'Supprimer la zone de livraison';

  @override
  String deleteDeliveryAreaConfirmation(String name) {
    return 'Supprimer $name ? Les clients de cette zone ne pourront plus commander.';
  }

  @override
  String get coordinatesInvalid => 'Latitude de -90 à 90, longitude de -180 à 180';

  @override
  String get radiusOutOfRange => 'Le rayon va de 0,1 à 100 km';

  @override
  String get payFromPlatform => 'Payer depuis la plateforme';

  @override
  String platformPaymentTitle(String name) {
    return 'Un paiement de la plateforme à $name';
  }

  @override
  String get platformPaymentHelp => 'Il compte aussitôt, et le bénéficiaire en est averti. Payer plus que le dû lui fait devoir la différence à la plateforme.';

  @override
  String get platformPaymentRecorded => 'Paiement de la plateforme enregistré';

  @override
  String get paidByThePlatform => 'Payé par la plateforme';

  @override
  String get paidBeyondWhatWasOwed => 'Payé au-delà du dû';

  @override
  String get systemAccount => 'Système';

  @override
  String ratingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis',
      one: '1 avis',
    );
    return '$_temp0';
  }

  @override
  String get setOffLabel => 'Compensation';

  @override
  String get yesterday => 'Hier';

  @override
  String get allKinds => 'Tous les types';

  @override
  String get historyPaid => 'Payé';

  @override
  String get historyReceived => 'Reçu';

  @override
  String get setOffExplanation => 'Ce que la plateforme lui devait, déduit de ce qu\'il devait à la plateforme. Aucun argent n\'a été remis.';

  @override
  String paymentForDays(String from, String to) {
    return 'Du $from au $to';
  }

  @override
  String get afterSetOff => 'Après compensation';

  @override
  String get drawZonesOnMap => 'Dessiner sur la carte';

  @override
  String get newCircle => 'Nouveau cercle';

  @override
  String get circleLarger => 'Agrandir le cercle';

  @override
  String get circleSmaller => 'Réduire le cercle';

  @override
  String get zoomIn => 'Zoom avant';

  @override
  String get zoomOut => 'Zoom arrière';

  @override
  String get showAllZones => 'Voir toutes les zones';

  @override
  String get mapHintPick => 'Touchez le nom d\'une zone pour la modifier, ou dessinez un nouveau cercle.';

  @override
  String get mapHintMove => 'Faites glisser le cercle pour le déplacer, ou le point sur son bord pour changer son rayon.';

  @override
  String get settingOn => 'Activé';

  @override
  String get settingOff => 'Désactivé';

  @override
  String get ordersCompleted => 'Terminées';

  @override
  String get restaurantCommissions => 'Commissions des restaurants et magasins';

  @override
  String get restaurantCommissionsEntryHint => 'Un taux convenu avec un restaurant ou un magasin, à la place du taux général';

  @override
  String get restaurantCommissionsHelp => 'Un restaurant ou un magasin sans taux propre paie le taux général. 0 signifie aucune commission. Un changement s\'applique aux commandes passées après lui.';

  @override
  String get searchRestaurantsByName => 'Restaurant ou magasin';

  @override
  String get noRestaurantsFound => 'Aucun restaurant ni magasin trouvé';

  @override
  String commissionGlobalRate(String rate) {
    return 'Taux général · $rate %';
  }

  @override
  String commissionOwnRate(String rate) {
    return 'Taux propre · $rate %';
  }

  @override
  String useGlobalCommission(String rate) {
    return 'Appliquer le taux général ($rate %)';
  }

  @override
  String get commissionPercentLabel => 'Commission (%)';

  @override
  String get commissionPercentInvalid => 'Saisissez un pourcentage de 0 à 100';

  @override
  String get driverCommissions => 'Commissions des livreurs';

  @override
  String get driverCommissionsEntryHint => 'Un taux convenu avec un livreur, à la place du taux général';

  @override
  String get driverCommissionsHelp => 'Un livreur sans taux propre paie le taux général sur chaque frais de livraison. 0 signifie aucune commission. Un changement s\'applique aux commandes qu\'il prend après lui.';

  @override
  String get searchDriversByName => 'Nom du livreur';

  @override
  String get noDriversFound => 'Aucun livreur trouvé';

  @override
  String get orders => 'Commandes';

  @override
  String get orderDetails => 'Détails de la commande';

  @override
  String orderNumber(String number) {
    return 'Commande $number';
  }

  @override
  String get noOrdersForFilters => 'Aucune commande pour ces filtres';

  @override
  String get orderGroupAll => 'Tous les statuts';

  @override
  String get orderGroupCurrent => 'En cours';

  @override
  String get orderGroupFinished => 'Terminées';

  @override
  String get orderGroupRejected => 'Refusées';

  @override
  String get orderGroupCancelled => 'Annulées';

  @override
  String get orderStatusPendingVerification => 'En attente de vérification';

  @override
  String get orderStatusWaitingForRestaurant => 'En attente du restaurant';

  @override
  String get orderStatusWaitingForStore => 'En attente du magasin';

  @override
  String get orderStatusRefusedByOperator => 'Refusée par l\'opérateur';

  @override
  String get orderStatusAcceptedByRestaurant => 'Acceptée par le restaurant';

  @override
  String get orderStatusAcceptedByStore => 'Acceptée par le magasin';

  @override
  String get orderStatusRefusedByRestaurant => 'Refusée par le restaurant';

  @override
  String get orderStatusRefusedByStore => 'Refusée par le magasin';

  @override
  String get orderStatusCancelledByRestaurant => 'Annulée par le restaurant';

  @override
  String get orderStatusCancelledByStore => 'Annulée par le magasin';

  @override
  String get orderStatusPreparing => 'En préparation';

  @override
  String get orderStatusReady => 'Prête à être récupérée';

  @override
  String get orderStatusDriverAssigned => 'Livreur assigné';

  @override
  String get orderStatusPickedUp => 'Récupérée par le livreur';

  @override
  String get orderStatusOnItsWay => 'En cours de livraison';

  @override
  String get orderStatusDriverAtDoor => 'Livreur à la porte';

  @override
  String get orderStatusDelivered => 'Livrée';

  @override
  String get orderStatusHandedToCustomer => 'Remise au client';

  @override
  String get orderStatusServed => 'Servie';

  @override
  String get orderStatusCancelledByCustomer => 'Annulée par le client';

  @override
  String get orderStatusCancelledByOperator => 'Annulée par l\'opérateur';

  @override
  String get orderStatusCancelledByManager => 'Annulée par le gestionnaire';

  @override
  String get orderStatusRefunded => 'Remboursée';

  @override
  String get orderTypeDelivery => 'Livraison';

  @override
  String get orderTypeTakeout => 'À emporter';

  @override
  String get storePickup => 'Retrait en magasin';

  @override
  String get orderTypeDineIn => 'Sur place';

  @override
  String orderScheduledFor(String time) {
    return 'Programmée : $time';
  }

  @override
  String orderPreviousDriver(String name) {
    return 'Livreur précédent : $name';
  }

  @override
  String get orderNoDriverYet => 'Pas encore de livreur';

  @override
  String orderConfirmedByOperator(String name) {
    return 'Confirmée par l\'opérateur : $name';
  }

  @override
  String orderRefusedByOperator(String name) {
    return 'Refusée par l\'opérateur : $name';
  }

  @override
  String get paymentCash => 'Espèces';

  @override
  String get paymentPaid => 'Payée';

  @override
  String get paymentNotPaidYet => 'Pas encore payée';

  @override
  String get paymentFailed => 'Paiement échoué';

  @override
  String get orderTimeline => 'Chronologie';

  @override
  String get orderDishes => 'Plats';

  @override
  String get orderProducts => 'Produits';

  @override
  String get itemNotAvailable => 'Non disponible';

  @override
  String get ifMissingRemoveIt => 'Si un produit manque : le retirer';

  @override
  String get ifMissingCancelOrder => 'Si un produit manque : annuler la commande';

  @override
  String get orderPrice => 'Prix';

  @override
  String get orderPayment => 'Paiement';

  @override
  String get orderAddress => 'Adresse';

  @override
  String get orderInstructions => 'Instructions de livraison';

  @override
  String get orderBirthdayGift => 'Cadeau d\'anniversaire';

  @override
  String get orderDishesTotal => 'Total des plats';

  @override
  String get orderProductsTotal => 'Total des produits';

  @override
  String get orderDishesDiscount => 'Remise sur les plats';

  @override
  String get orderProductsDiscount => 'Remise sur les produits';

  @override
  String get orderTotalAfterDishesDiscount => 'Total après la remise sur les plats';

  @override
  String get orderTotalAfterProductsDiscount => 'Total après la remise sur les produits';

  @override
  String get orderLoyaltyDiscount => 'Remise des points de fidélité';

  @override
  String get orderTotalAfterLoyaltyDiscount => 'Total après la remise des points de fidélité';

  @override
  String get orderDeliveryDiscount => 'Remise sur la livraison';

  @override
  String get orderTotalAfterDeliveryDiscount => 'Total après la remise sur la livraison';

  @override
  String get orderWholeOrderDiscount => 'Remise sur toute la commande';

  @override
  String get orderTotalAfterWholeOrderDiscount => 'Total après la remise sur toute la commande';

  @override
  String get orderNetTotal => 'Total net';

  @override
  String get totalWhenOrdered => 'Total à la commande';

  @override
  String platformShareOfDishes(String percent) {
    return 'Part de la plateforme sur les plats ($percent %)';
  }

  @override
  String platformShareOfDelivery(String percent) {
    return 'Part de la plateforme sur la livraison ($percent %)';
  }

  @override
  String get roundedUpTo5 => 'Arrondi aux 5 DZD supérieurs';

  @override
  String get orderSettlement => 'Règlement';

  @override
  String moneyRestaurantCommission(String percent) {
    return 'Commission du restaurant ($percent %)';
  }

  @override
  String moneyStoreCommission(String percent) {
    return 'Commission du magasin ($percent %)';
  }

  @override
  String moneyDriverCommission(String percent) {
    return 'Commission du livreur ($percent %)';
  }

  @override
  String get moneyCommissionCollected => 'Commission due à la plateforme';

  @override
  String get moneyCommissionAbsorbed => 'Commission absorbée par les coupons';

  @override
  String get moneyPlatformCoupons => 'Coupons de la plateforme';

  @override
  String get moneyDriverBonus => 'Bonus du livreur';

  @override
  String get moneyCommissionAbsorbedByBonus => 'Commission absorbée par le bonus du livreur';

  @override
  String get moneyCommissionAbsorbedByCouponsAndBonus => 'Commission absorbée par les coupons et le bonus du livreur';

  @override
  String get moneyRoundingIncome => 'Arrondi du paiement client';

  @override
  String get moneyWaitsForDriver => 'Les espèces sont réparties dès qu\'un livreur prend la commande.';

  @override
  String get moneyOrderResult => 'Résultat de la commande';

  @override
  String get moneyCollected => 'Espèces encaissées auprès du client';

  @override
  String get moneyDriverKeeps => 'Gardé par le livreur';

  @override
  String get moneyDriverToRestaurant => 'Remis par le livreur au restaurant';

  @override
  String get moneyDriverToStore => 'Remis par le livreur au magasin';

  @override
  String get moneyHeldForPlatform => 'Gardé pour la plateforme';

  @override
  String get moneyRestaurantKeeps => 'Gardé par le restaurant';

  @override
  String get moneyStoreKeeps => 'Gardé par le magasin';

  @override
  String get moneyPayableToRestaurantBefore => 'À payer au restaurant avant l\'arrondi';

  @override
  String get moneyPayableToStoreBefore => 'À payer au magasin avant l\'arrondi';

  @override
  String get moneyPayableToRestaurant => 'À payer au restaurant';

  @override
  String get moneyPayableToStore => 'À payer au magasin';

  @override
  String get moneyPayableToDriverBefore => 'À payer au livreur avant l\'arrondi';

  @override
  String get moneyPayableToDriver => 'À payer au livreur';

  @override
  String get moneyRoundingApplied => 'Arrondi déduit';

  @override
  String get moneyOwedByDriver => 'Dû par le livreur';

  @override
  String get moneyRoundingHeld => 'Dont arrondi gardé par le livreur';

  @override
  String get moneyOwedByRestaurant => 'Dû par le restaurant';

  @override
  String get moneyOwedByStore => 'Dû par le magasin';

  @override
  String moneySettledAt(String time) {
    return 'Réglée le $time';
  }

  @override
  String moneyReversedAt(String time) {
    return 'Règlement annulé le $time';
  }

  @override
  String get moneyNotSettled => 'Pas encore réglée';

  @override
  String get wholeDinarsOnly => 'Les espèces se paient en dinars entiers.';

  @override
  String centimesKept(String amount) {
    return '$amount restent dus pour un prochain paiement : les espèces se paient en dinars entiers.';
  }

  @override
  String get reasonOrderShare => 'Part non couverte par les espèces';

  @override
  String get financeReport => 'Rapport financier';

  @override
  String financeReportNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commandes réglées selon les règles en vigueur depuis le 16 décembre 2026, au jour de leur livraison.',
      one: '1 commande réglée selon les règles en vigueur depuis le 16 décembre 2026, au jour de sa livraison.',
      zero: 'Aucune commande réglée selon les règles en vigueur depuis le 16 décembre 2026 ces jours-là.',
    );
    return '$_temp0';
  }

  @override
  String get financeRoundingIncome => 'Recette d\'arrondi';

  @override
  String get financeRoundingIncomeDesc => 'Ce que les clients ont payé au-delà du montant de leur commande, jusqu\'aux 5 DZD supérieurs. Compté une fois par commande.';

  @override
  String get financeRoundingToDrivers => 'Arrondi déduit de ce que la plateforme doit aux livreurs';

  @override
  String get financeRoundingToRestaurants => 'Arrondi déduit de ce que la plateforme doit aux restaurants et magasins';

  @override
  String get financeRoundingHeld => 'Arrondi gardé par les livreurs';

  @override
  String get financeRoundingHeldDesc => 'L\'arrondi que les livreurs gardent pour la plateforme, jusqu\'à ce qu\'ils lui paient ce qu\'ils lui doivent.';

  @override
  String get financeCommissionAccrued => 'Commission acquise';

  @override
  String get financeCommissionAccruedDesc => 'La commission sur les plats des restaurants, les produits des magasins et les frais de livraison des livreurs, aux taux propres à chaque commande.';

  @override
  String get financeCommissionFromRestaurants => 'Des restaurants et magasins';

  @override
  String get financeCommissionFromDrivers => 'Des livreurs';

  @override
  String get financeCommissionCollectedDesc => 'La part de la commission que les livreurs, les restaurants et les magasins doivent à la plateforme, déjà payée ou non.';

  @override
  String get financeCommissionAbsorbedDesc => 'La commission pour laquelle les coupons n\'ont laissé aucune espèce. Elle n\'est jamais due à la plateforme.';

  @override
  String get financeDiscountsPlatform => 'Remises payées par la plateforme';

  @override
  String get financeDiscountsRestaurants => 'Remises payées par les restaurants et magasins';

  @override
  String get financeDiscountsDrivers => 'Remises payées par les livreurs';

  @override
  String get financeDriverBonuses => 'Bonus des livreurs';

  @override
  String get financeDriverBonusesDesc => 'Ce que les opérateurs ont ajouté à la part des livreurs en renvoyant des commandes qu\'aucun livreur ne prenait. La plateforme les paie.';

  @override
  String get financeCommissionAbsorbedWithBonuses => 'Commission absorbée par les coupons et les bonus des livreurs';

  @override
  String get financeCommissionAbsorbedWithBonusesDesc => 'La commission pour laquelle les coupons et les bonus des livreurs n\'ont laissé aucune espèce. Elle n\'est jamais due à la plateforme.';

  @override
  String get financePlatformResult => 'Résultat de la plateforme';

  @override
  String get financePlatformResultDesc => 'La commission acquise, moins les coupons de la plateforme et les bonus des livreurs, plus l\'arrondi.';

  @override
  String dishOptionNo(String name) {
    return 'Sans $name';
  }

  @override
  String dishOptionExtra(String name) {
    return '$name en plus';
  }

  @override
  String dishOptionWith(String name) {
    return 'Avec $name';
  }

  @override
  String dishOptionRegular(String name) {
    return '$name normal';
  }

  @override
  String get stepPlaced => 'Commande passée';

  @override
  String get stepAutoConfirmed => 'Transmise sans vérification (client de confiance)';

  @override
  String get stepOperatorConfirmed => 'Confirmée par l\'opérateur';

  @override
  String get stepReceivedByRestaurant => 'Reçue par le restaurant';

  @override
  String get stepReceivedByStore => 'Reçue par le magasin';

  @override
  String get stepPrepareAgain => 'Renvoyée au restaurant pour être préparée à nouveau';

  @override
  String get stepStorePrepareAgain => 'Renvoyée au magasin pour être préparée à nouveau';

  @override
  String get stepPreparing => 'Préparation commencée';

  @override
  String stepDriverAssigned(String name) {
    return 'Livreur assigné : $name';
  }

  @override
  String get stepDriverDeclined => 'Un livreur l\'a refusée';

  @override
  String get stepDriverGaveBack => 'Le livreur l\'a rendue';

  @override
  String get stepResentToPool => 'Proposée de nouveau aux livreurs';

  @override
  String get stepNoDriverAlert => 'Aucun livreur ne l\'a prise : les opérateurs ont été alertés';

  @override
  String stepStatusChanged(String status) {
    return 'Statut modifié : $status';
  }

  @override
  String get maxOrderDzd => 'Commande max (DZD)';

  @override
  String get maxOrderBelowMin => 'Au moins la commande min';

  @override
  String get maxDishesInOrder => 'Plats max dans la commande';

  @override
  String get maxDishesHelp => '1 : un seul plat. Le même plat deux fois compte pour deux.';

  @override
  String get whoCanUseIt => 'Qui peut l\'utiliser';

  @override
  String get everyCustomer => 'Tous les clients';

  @override
  String get chooseCustomer => 'Choisir un client';

  @override
  String get changeCustomer => 'Changer';

  @override
  String get firstOrderOnly => 'Première commande seulement';

  @override
  String get firstOrderOnlyHint => 'Pour un client qui n\'a jamais commandé : une commande refusée ou annulée ne compte pas';

  @override
  String get canBeCombined => 'Cumulable';

  @override
  String get canBeCombinedHint => 'Avec un autre coupon du même type sur une commande, si les paramètres en permettent plus d\'un';

  @override
  String get campaignOptional => 'Campagne (Optionnel)';

  @override
  String get noCampaign => 'Aucune campagne';

  @override
  String get chooseCampaign => 'Choisir une campagne';

  @override
  String get changeCampaign => 'Changer';

  @override
  String get searchCustomers => 'Nom ou téléphone';

  @override
  String get noCustomersFound => 'Aucun client trouvé';

  @override
  String upToDishes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jusqu\'à $count plats',
      one: 'Un seul plat',
    );
    return '$_temp0';
  }

  @override
  String ordersUpTo(String amount) {
    return 'Commandes jusqu\'à $amount';
  }

  @override
  String forCustomer(String name) {
    return 'Pour $name';
  }

  @override
  String get results => 'Résultats';

  @override
  String get campaigns => 'Campagnes';

  @override
  String get newCampaign => 'Nouvelle campagne';

  @override
  String get editCampaign => 'Modifier la campagne';

  @override
  String get campaignName => 'Nom de la campagne';

  @override
  String get campaignNameRequired => 'Saisissez le nom de la campagne';

  @override
  String get searchCampaigns => 'Rechercher une campagne';

  @override
  String get noCampaignsYet => 'Aucune campagne pour le moment';

  @override
  String get noCampaignsYetHint => 'Une campagne regroupe les codes que vous diffusez, pour voir ce qu\'ils ont rapporté';

  @override
  String get noCampaignsFound => 'Aucune campagne trouvée';

  @override
  String campaignCodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count codes',
      one: '1 code',
      zero: 'Aucun code pour le moment',
    );
    return '$_temp0';
  }

  @override
  String activeCodesCount(int count) {
    return 'Actifs : $count';
  }

  @override
  String get customersLabel => 'Clients';

  @override
  String get newCode => 'Nouveau code';

  @override
  String get whichKindOfCode => 'Quel type de code ?';

  @override
  String get seeItsOrders => 'Voir ses commandes';

  @override
  String ordersWith(String label) {
    return 'Commandes avec $label';
  }

  @override
  String get campaignCodes => 'Codes';

  @override
  String get noCodesInCampaign => 'Aucun code pour le moment : créez-en un avec « Nouveau code », plusieurs avec « Plusieurs codes », ou choisissez cette campagne sur un coupon';

  @override
  String get severalCodes => 'Plusieurs codes';

  @override
  String get oncePerCustomer => 'Une fois par client';

  @override
  String get oncePerCustomerHint => 'Chaque client peut utiliser un seul code de la campagne, une seule fois';

  @override
  String get howManyCodes => 'Nombre de codes';

  @override
  String fromOneTo(int max) {
    return 'De 1 à $max';
  }

  @override
  String get codesStart => 'Début des codes (Optionnel)';

  @override
  String get codesStartHelp => 'Suivi de 8 lettres et chiffres, comme HANYA7K4RWX2F';

  @override
  String get typeCodesMyself => 'Saisir moi-même les codes';

  @override
  String get typeCodesMyselfHint => 'Par exemple un par canal : FB10, INSTA10';

  @override
  String get oneCodePerLine => 'Un code par ligne';

  @override
  String codesWrong(String codes) {
    return '3 à 50 lettres sans accent ou chiffres, rien d\'autre : $codes';
  }

  @override
  String codesRepeated(String codes) {
    return 'Saisi plusieurs fois : $codes';
  }

  @override
  String codesAtMost(int max) {
    return '$max codes au maximum à la fois';
  }

  @override
  String get usesOfEachCode => 'Utilisations de chaque code';

  @override
  String get emptyNoLimit => 'Vide : sans limite';

  @override
  String usesOfEachCodeAre(String uses) {
    return 'Utilisations de chaque code : $uses';
  }

  @override
  String get noLimit => 'sans limite';

  @override
  String createCodesQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Créer $count codes ?',
      one: 'Créer 1 code ?',
    );
    return '$_temp0';
  }

  @override
  String codesMadeOn(String date) {
    return 'Date de création : $date';
  }

  @override
  String get copyAll => 'Tout copier';

  @override
  String get fileForExcel => 'Fichier Excel';

  @override
  String get copyCode => 'Copier le code';

  @override
  String codeCopied(String code) {
    return '$code copié';
  }

  @override
  String codesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count codes copiés',
      one: '1 code copié',
    );
    return '$_temp0';
  }

  @override
  String get fileNotShared => 'Impossible de partager le fichier';

  @override
  String resultsOf(String code) {
    return 'Résultats de $code';
  }

  @override
  String get notUsedYet => 'Aucune commande ne l\'a encore utilisé';

  @override
  String get resultsPlaced => 'Passées';

  @override
  String get resultsFailed => 'Refusées ou annulées';

  @override
  String get newCustomers => 'Nouveaux clients';

  @override
  String get resultsSales => 'Ventes des commandes terminées';

  @override
  String get discountPaidByPlatform => 'Remise payée par la plateforme';

  @override
  String get discountPaidByRestaurants => 'Remise payée par les restaurants et magasins';

  @override
  String get platformShare => 'Part de la plateforme';

  @override
  String get afterwards => 'Ensuite';

  @override
  String get cameBack => 'Revenus';

  @override
  String get afterwardsInfo => 'Commandes terminées que les mêmes clients ont passées ensuite, sans ces codes, jusqu\'à aujourd\'hui';

  @override
  String get sales => 'Ventes';

  @override
  String get platformBalance => 'Bilan de la plateforme';

  @override
  String get platformBalanceInfo => 'Sa part de ces commandes et des suivantes, moins la remise qu\'elle a payée. Un client est nouveau sans commande terminée avant, sur le même compte.';

  @override
  String get costPerNewCustomer => 'Coût par nouveau client';

  @override
  String get byDay => 'Par jour';

  @override
  String get deliveryFeeSessions => 'Frais de livraison selon l\'heure';

  @override
  String get deliveryFeeSessionsEntryHint => 'Un autre prix par mètre aux heures que vous choisissez';

  @override
  String get deliveryFeeSessionsHelp => 'Aux heures d\'un créneau activé, chaque mètre de route coûte le prix du créneau ; aux autres heures, le prix par mètre habituel. Une commande programmée paie le prix de l\'heure où elle est livrée. Désactivez un créneau pour le garder pour plus tard.';

  @override
  String get noFeeSlots => 'Aucun créneau : le prix par mètre habituel';

  @override
  String get addFeeSlot => 'Ajouter un créneau';

  @override
  String newFeeSlotOn(String day) {
    return 'Nouveau créneau · $day';
  }

  @override
  String feeSlotOn(String day) {
    return 'Créneau · $day';
  }

  @override
  String get deleteFeeSlot => 'Supprimer le créneau';

  @override
  String get feeSessionStartsAt => 'Début';

  @override
  String get feeSessionEndsAt => 'Fin';

  @override
  String get feeSessionHoursHelp => 'Une fin avant le début déborde sur le lendemain ; la même heure pour les deux couvre toute la journée.';

  @override
  String get feeSessionPrice => 'Prix par mètre';

  @override
  String feeSessionPriceText(String price, String currency) {
    return '$price $currency par mètre';
  }

  @override
  String get feeSessionAllDay => 'Toute la journée';

  @override
  String feeSessionHoursNextDay(String start, String end) {
    return '$start – $end (le lendemain)';
  }

  @override
  String get feeSessionChooseHours => 'Choisissez l\'heure de début et l\'heure de fin';

  @override
  String get feeSessionPriceOutOfRange => 'Le prix par mètre va de 0 à 9999';

  @override
  String feeSlotOverlaps(String day, String hours) {
    return 'Ces horaires chevauchent le créneau de $day $hours, qui est activé : modifiez-les, ou désactivez d\'abord ce créneau.';
  }

  @override
  String get deliveryFeeSessionsSaved => 'Frais de livraison selon l\'heure enregistrés';

  @override
  String get rainFee => 'Frais de livraison sous la pluie';

  @override
  String get rainFeeEntryHint => 'Un supplément fixe quand de la pluie est prévue';

  @override
  String get rainFeeOff => 'Les prix de pluie sont désactivés : les livraisons coûtent le prix habituel. Activez-les dans les paramètres de la plateforme, à la page Frais de livraison.';

  @override
  String get rainFeeNow => 'Maintenant';

  @override
  String get rainFeeNowHelp => 'Ce qu\'une livraison paie pour la pluie à cette heure, dans chaque zone';

  @override
  String get rainFeeNowHelpOff => 'Ce qu\'une livraison paierait pour la pluie à cette heure, dans chaque zone, une fois les prix de pluie activés';

  @override
  String get rainFeeNoZones => 'Aucune zone de livraison n\'est activée.';

  @override
  String rainZoneMm(String mm) {
    return '$mm mm de pluie cette heure-ci';
  }

  @override
  String get rainZoneDry => 'Pas de pluie cette heure-ci';

  @override
  String get rainZoneUnknown => 'Pas de prévision pour l\'instant';

  @override
  String rainExtra(String amount, String currency) {
    return '+$amount $currency';
  }

  @override
  String get rainNoExtra => 'Aucun supplément';

  @override
  String get rainOverrideTitle => 'La prévision est remplacée';

  @override
  String rainOverrideRain(String mm, String time) {
    return 'Pluie dès $mm mm par heure, jusqu\'à $time';
  }

  @override
  String rainOverrideNoRain(String time) {
    return 'Pas de pluie, jusqu\'à $time';
  }

  @override
  String rainOverrideBy(String name) {
    return 'Par $name';
  }

  @override
  String get rainOverrideStop => 'Arrêter';

  @override
  String get rainOverrideButton => 'Remplacer la prévision';

  @override
  String get rainOverrideHelp => 'Pour quand la prévision se trompe : votre choix s\'applique dans toutes les zones jusqu\'à la fin, puis la prévision reprend la main.';

  @override
  String get rainOverrideNone => 'Pas de pluie';

  @override
  String get rainOverrideFor => 'Pendant';

  @override
  String rainHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours heures',
      one: '1 heure',
    );
    return '$_temp0';
  }

  @override
  String get rainOverrideApply => 'Appliquer';

  @override
  String get rainLevels => 'Niveaux de pluie';

  @override
  String get rainLevelsHelp => 'La pluie prévue dans l\'heure, au centre de la zone de livraison du client, choisit le niveau : le plus haut qu\'elle atteint ajoute son montant aux frais de livraison, arrondi au-dessus comme le reste des frais. Sous le premier niveau, rien n\'est ajouté. Une commande programmée paie la pluie prévue à son heure.';

  @override
  String rainLevelTitle(String mm) {
    return 'Dès $mm mm de pluie par heure';
  }

  @override
  String get noRainLevels => 'Aucun niveau : la pluie n\'ajoute rien';

  @override
  String get addRainLevel => 'Ajouter un niveau';

  @override
  String get newRainLevel => 'Nouveau niveau';

  @override
  String get rainLevelEdit => 'Niveau de pluie';

  @override
  String get deleteRainLevel => 'Supprimer le niveau';

  @override
  String get rainLevelMm => 'Dès (mm par heure)';

  @override
  String get rainLevelMmHelp => 'La prévision lisse les averses : plus de 5 mm en une heure y est rare.';

  @override
  String get rainLevelExtra => 'Supplément livraison';

  @override
  String get rainLevelMmOutOfRange => 'La pluie va de 0,1 à 100 mm';

  @override
  String get rainLevelExtraOutOfRange => 'Le supplément est un nombre entier de 0 à 9999';

  @override
  String get rainLevelTaken => 'Un autre niveau commence à cette quantité de pluie';

  @override
  String get rainFeeSaved => 'Niveaux de pluie enregistrés';

  @override
  String get rainOverrideStopped => 'La prévision reprend la main';

  @override
  String get rainDataCredit => 'Données météo : MET Norway';

  @override
  String get settingRainFeeEnabledName => 'Prix de pluie';

  @override
  String get settingRainFeeEnabledRole => 'Quand de la pluie est prévue, une livraison coûte un supplément fixe';

  @override
  String get settingRainFeeEnabledHelp => 'La prévision de MET Norway, au centre de la zone de livraison du client, donne à chaque heure un niveau de pluie, dont le supplément s\'ajoute aux frais de livraison avec la commission habituelle. Réglez les niveaux, et remplacez la prévision quand elle se trompe, sur la page Frais de livraison sous la pluie. Désactivé, la pluie n\'ajoute rien, prévision remplacée ou non.';

  @override
  String get rainLevelOutOfOrder => 'Une pluie plus forte ne peut pas coûter moins qu\'une pluie plus faible';

  @override
  String orderFeeHourPrice(String price) {
    return 'Prix de l\'heure : $price';
  }

  @override
  String orderFeeRain(String extra) {
    return 'Pluie : $extra';
  }

  @override
  String get catalog => 'Catalogue';

  @override
  String get searchCatalog => 'Nom ou code-barres';

  @override
  String get catalogEmpty => 'Aucun produit vérifié pour l\'instant';

  @override
  String get catalogEmptyHint => 'Les magasins y choisissent leurs produits, et chacun fixe son prix. Touchez + pour en ajouter un.';

  @override
  String get noProductsFound => 'Aucun produit trouvé';

  @override
  String get addProduct => 'Ajouter un produit';

  @override
  String get editProduct => 'Modifier le produit';

  @override
  String get productName => 'Nom du produit';

  @override
  String get productNameRequired => 'Écrivez le nom du produit';

  @override
  String get howItIsSold => 'Mode de vente';

  @override
  String get soldByPiece => 'À la pièce';

  @override
  String get soldByWeight => 'Au poids';

  @override
  String get barcodeOptional => 'Code-barres (facultatif)';

  @override
  String get barcodeHint => 'Les chiffres sous les barres';

  @override
  String get scanBarcode => 'Scanner le code-barres avec l\'appareil photo';

  @override
  String get scannerUnavailable => 'Le lecteur ne s\'est pas ouvert. Vérifiez la connexion internet et réessayez, ou tapez les chiffres.';

  @override
  String barcodeIs(String barcode) {
    return 'Code-barres : $barcode';
  }

  @override
  String get productSaved => 'Produit enregistré';

  @override
  String get selectImage => 'Sélectionner une image';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get chooseFromGallery => 'Choisir dans la galerie';

  @override
  String get cropPhoto => 'Recadrer la photo';

  @override
  String get photoNotPicked => 'La photo n\'a pas pu être utilisée. Vérifiez que l\'application peut accéder à l\'appareil photo et à vos photos, puis réessayez.';

  @override
  String get kinds => 'Types de commerces';

  @override
  String get kindsHint => 'Les clients voient d\'abord ces images sur leur accueil, dans cet ordre. Un changement s\'affiche au prochain démarrage de leur application.';

  @override
  String get addKind => 'Ajouter un type';

  @override
  String get editKind => 'Modifier le type';

  @override
  String get kindSaved => 'Type enregistré';

  @override
  String get newKindHint => 'Les clients ne voient pas un nouveau type tant que vous ne l\'activez pas dans la liste.';

  @override
  String get nameInArabic => 'Nom en arabe';

  @override
  String get nameInFrench => 'Nom en français';

  @override
  String get nameInEnglish => 'Nom en anglais';

  @override
  String get kindNameRequired => 'Écrivez le nom dans les trois langues';

  @override
  String get kindWorksLike => 'Ses commerces fonctionnent comme';

  @override
  String get kindWorksLikeHint => 'Un restaurant vend des plats, un magasin vend des produits. Ce choix est définitif.';

  @override
  String placesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commerces',
      one: '1 commerce',
      zero: 'Aucun commerce',
    );
    return '$_temp0';
  }

  @override
  String get kindOfPlace => 'Type de commerce';

  @override
  String hiddenKind(String name) {
    return '$name (masqué)';
  }

  @override
  String get placeKindSaved => 'Type de commerce modifié';

  @override
  String get stepOpenedToAll => 'Proposée à tous les livreurs';

  @override
  String stepFeeAdded(String price) {
    return '$price ajoutés aux frais de livraison';
  }

  @override
  String orderFeeAdded(String price) {
    return 'Ajouté par le client : $price';
  }

  @override
  String get moneyRestaurantAdded => 'Ajouté par le restaurant pour le livreur';

  @override
  String get moneyStoreAdded => 'Ajouté par le magasin pour le livreur';

  @override
  String get settingWaitForDriverBeforePreparingName => 'Attendre un livreur avant la préparation';

  @override
  String get settingWaitForDriverBeforePreparingRole => 'Une livraison n\'est préparée qu\'une fois acceptée par un livreur';

  @override
  String get settingWaitForDriverBeforePreparingHelp => 'Le restaurant ou le magasin accepte la commande, puis les livreurs sont sollicités, et rien n\'est préparé tant qu\'aucun n\'a accepté. Si personne n\'accepte, le client peut ajouter un montant aux frais de livraison, attendre, ou annuler sans frais. Désactivé, une livraison peut être préparée aussitôt et le client ne peut rien ajouter. Les retraits et les repas sur place n\'ont pas de livreur et n\'attendent jamais.';

  @override
  String get settingNoDriverCustomerMinutesName => 'Temps avant de prévenir le client';

  @override
  String get settingNoDriverCustomerMinutesRole => 'Temps laissé aux livreurs avant de dire au client que personne n\'a accepté';

  @override
  String get settingNoDriverCustomerMinutesHelp => 'Après ce délai, ou dès que tous les livreurs ont refusé, le client reçoit une alerte et peut ajouter un montant aux frais de livraison, attendre, ou annuler sans frais. Chaque fois que le client ajoute un montant, les livreurs sont sollicités de nouveau pendant le même délai. Quand un restaurant demande d\'abord à ses livreurs préférés, ils ont ce délai avant tous les autres. Le serveur vérifie toutes les 5 minutes : l\'alerte peut arriver jusqu\'à 5 minutes plus tard.';

  @override
  String get settingMaxDeliveryFeeAddedName => 'Maximum que le client peut ajouter';

  @override
  String get settingMaxDeliveryFeeAddedRole => 'Aux frais de livraison d\'une commande, tous ses ajouts compris';

  @override
  String get settingMaxDeliveryFeeAddedHelp => 'Quand aucun livreur n\'accepte, le client peut ajouter 20, 50 ou 100 DZD, ou saisir un montant : un multiple de 5, au moins 20. Les livreurs sont alors sollicités de nouveau avec les nouveaux frais. La plateforme prélève son pourcentage dessus, comme sur le reste des frais de livraison, et ce qui reste revient au livreur. 0 n\'autorise aucun ajout, de même que tout montant inférieur à 20.';

  @override
  String get settingScheduledDeliveryOpensMinutesName => 'Livraison ouverte avant son heure';

  @override
  String get settingScheduledDeliveryOpensMinutesRole => 'Combien de temps avant son heure le restaurant ou le magasin et les livreurs reçoivent une livraison programmée';

  @override
  String get settingScheduledDeliveryOpensMinutesHelp => 'Avec 15, une livraison prévue à 20:00 s\'ouvre à 19:45 : elle rejoint les nouvelles commandes de son restaurant ou magasin, et les livreurs peuvent l\'accepter, pour qu\'elle soit préparée à temps. Elle n\'est jamais marquée prête avant son heure. Avec 0, elle s\'ouvre à son heure, comme lorsque les livraisons n\'attendent pas de livreur.';

  @override
  String get settingNoDriverCancelMinutesName => 'Temps avant l\'annulation de la commande';

  @override
  String get settingNoDriverCancelMinutesRole => 'Combien de temps une commande attend un livreur avant d\'être annulée automatiquement';

  @override
  String get settingNoDriverCancelMinutesHelp => 'Une commande qu\'aucun livreur n\'a acceptée pendant ce délai, et donc pas préparée, est annulée automatiquement : sinon un livreur pourrait l\'accepter le lendemain matin, et elle serait préparée pour personne. Le client et le restaurant ou le magasin en reçoivent la raison. Une commande déjà préparée n\'est jamais annulée automatiquement. Les minutes repartent quand un opérateur la propose de nouveau, ou quand un livreur se désiste. 0 n\'annule jamais.';

  @override
  String get settingStuckOrderReminderMinutesName => 'Temps entre les rappels';

  @override
  String get settingStuckOrderReminderMinutesRole => 'À quelle fréquence la personne qui a une commande en retard reçoit un rappel';

  @override
  String get settingStuckOrderReminderMinutesHelp => 'Quand un restaurant, un magasin ou un livreur tarde (pas de réponse, préparation non commencée, pas marquée prête, pas livrée), il reçoit un rappel après ce nombre de minutes, puis à chaque fois que ce délai repasse. Les opérateurs sont rappelés de la même façon d\'une commande qui attend d\'être vérifiée. Le serveur vérifie toutes les cinq minutes : un rappel peut arriver jusqu\'à cinq minutes plus tard.';

  @override
  String get settingStuckOrderMaxRemindersName => 'Nombre de rappels';

  @override
  String get settingStuckOrderMaxRemindersRole => 'Combien de rappels avant d\'alerter les opérateurs';

  @override
  String get settingStuckOrderMaxRemindersHelp => 'Après ce nombre de rappels sans réaction, les opérateurs sont alertés et la commande apparaît parmi leurs commandes à problème. 0 passe aux opérateurs sans rappel.';

  @override
  String get settingStuckOrderOperatorMinutesName => 'Temps entre les alertes aux opérateurs';

  @override
  String get settingStuckOrderOperatorMinutesRole => 'Au bout de combien de temps les opérateurs sont alertés, puis alertés de nouveau';

  @override
  String get settingStuckOrderOperatorMinutesHelp => 'Une fois les rappels passés, les opérateurs sont alertés après ce nombre de minutes, puis à chaque fois que ce délai repasse, pour appeler ou annuler la commande.';

  @override
  String get settingStuckOrderMaxOperatorAlertsName => 'Nombre d\'alertes aux opérateurs';

  @override
  String get settingStuckOrderMaxOperatorAlertsRole => 'Combien de fois les opérateurs sont alertés d\'une commande en retard';

  @override
  String get settingStuckOrderMaxOperatorAlertsHelp => 'Après la dernière alerte, une commande que personne n\'a vérifiée ou à laquelle personne n\'a répondu est annulée automatiquement. Une commande acceptée par le restaurant ou le magasin ne l\'est jamais : elle reste parmi les commandes à problème jusqu\'à ce que quelqu\'un la termine. Avec 0, aucune alerte : les opérateurs ne voient pas la commande en retard.';

  @override
  String get settingStuckOrderCancelMinutesName => 'Temps avant l\'annulation';

  @override
  String get settingStuckOrderCancelMinutesRole => 'Combien de temps après la dernière alerte une commande restée sans réponse est annulée';

  @override
  String get settingStuckOrderCancelMinutesHelp => 'Seule une commande pas vérifiée ou restée sans réponse est annulée automatiquement. Le client en reçoit la raison, et le restaurant ou le magasin est prévenu si la commande lui était parvenue. Une fois acceptée, une commande n\'est jamais annulée automatiquement : c\'est l\'opérateur qui décide. 0 n\'annule jamais.';

  @override
  String get settingRestaurantAddsForDriverName => 'Part du restaurant ou du magasin pour le livreur';

  @override
  String get settingRestaurantAddsForDriverRole => 'Un restaurant ou un magasin peut payer au livreur une partie de la livraison';

  @override
  String get settingRestaurantAddsForDriverHelp => 'Dans son profil, chacun indique combien il ajoute pour le livreur, selon le prix de la commande, et il peut changer le montant d\'une commande en l\'acceptant. Le client paie le même prix : le livreur remet d\'autant moins au restaurant ou au magasin. La plateforme prélève aussi son pourcentage de la livraison dessus. Désactivé, rien n\'est ajouté aux nouvelles commandes, et les montants indiqués sont conservés pour le jour où vous le réactivez.';

  @override
  String get settingMaxRestaurantAddsForDriverName => 'Maximum que le restaurant ou le magasin peut ajouter';

  @override
  String get settingMaxRestaurantAddsForDriverRole => 'Le montant le plus élevé pour une commande';

  @override
  String get settingMaxRestaurantAddsForDriverHelp => 'Il limite les montants indiqués dans le profil et celui saisi en acceptant une commande. Dans tous les cas, un restaurant ou un magasin n\'ajoute jamais plus que le prix de ce qui a été commandé. 0 n\'autorise rien.';

  @override
  String get settingMaxNoDriverRemindersName => 'Nombre maximum de rappels aux opérateurs';

  @override
  String get settingMaxNoDriverRemindersRole => 'Combien de fois les opérateurs reçoivent un rappel pour une commande qu\'aucun livreur ne prend';

  @override
  String get settingMaxNoDriverRemindersHelp => 'Après la première alerte, les opérateurs reçoivent un rappel pour une commande qui attend toujours, au plus ce nombre de fois. La proposer de nouveau aux livreurs remet le compte à zéro. 0 ne fixe aucune limite.';

  @override
  String get placesTitle => 'Restaurants et magasins';

  @override
  String get placesHint => 'Désactivez un établissement pour le masquer aux clients : ils ne peuvent ni le trouver ni y commander. Les commandes déjà passées continuent, et son application fonctionne comme avant.';

  @override
  String get placeShown => 'Visible pour les clients';

  @override
  String get placeHidden => 'Masqué aux clients';

  @override
  String hidePlaceQuestion(String name) {
    return 'Masquer $name aux clients ?';
  }

  @override
  String showPlaceQuestion(String name) {
    return 'Afficher de nouveau $name aux clients ?';
  }

  @override
  String get hidePlaceExplained => 'Les clients ne le trouveront pas et ne pourront pas y commander. Les commandes déjà passées continuent, et son application fonctionne comme avant.';

  @override
  String get showPlaceExplained => 'Les clients le trouveront et pourront de nouveau y commander.';

  @override
  String get tellPlaceOwner => 'Prévenir le propriétaire';

  @override
  String get tellPlaceOwnerHint => 'Il reçoit une notification sur son téléphone.';

  @override
  String get placeOwnerMessage => 'Message au propriétaire (facultatif)';

  @override
  String get hidePlace => 'Masquer';

  @override
  String get showPlace => 'Afficher';

  @override
  String get appsStatus => 'État des applications';

  @override
  String get appsStatusHelp => 'En ligne : l\'application fonctionne comme d\'habitude. Hors ligne : elle n\'affiche qu\'un message, pendant que vous faites des modifications. Aperçu : tout peut être consulté, rien ne peut être modifié ni commandé.';

  @override
  String get allApps => 'Toutes les applications';

  @override
  String get appStatusOnline => 'En ligne';

  @override
  String get appStatusOffline => 'Hors ligne';

  @override
  String get appStatusPreview => 'Aperçu';

  @override
  String get offlineNote => 'Message de l\'écran Hors ligne';

  @override
  String get offlineNoteHelp => 'Facultatif : pourquoi, et quand les applications reviennent.';

  @override
  String ordersInProgressWarning(int count) {
    return 'Commandes en cours : $count. Elles n\'avanceront pas tant qu\'une application n\'est pas En ligne.';
  }

  @override
  String get appsStatusConfirmTitle => 'Arrêter les commandes en cours ?';

  @override
  String get appsStatusSaved => 'État des applications enregistré';

  @override
  String get storeCategories => 'Catégories';

  @override
  String get storeCategoriesHint => 'Les magasins rangent leurs produits dans ces catégories. Les clients les voient dans cet ordre.';

  @override
  String get addCategory => 'Ajouter une catégorie';

  @override
  String get editCategory => 'Modifier la catégorie';

  @override
  String get categorySaved => 'Catégorie enregistrée';

  @override
  String get categoryDeleted => 'Catégorie supprimée';

  @override
  String get deleteCategory => 'Supprimer la catégorie';

  @override
  String deleteCategoryQuestion(String name) {
    return 'Supprimer la catégorie « $name » ?';
  }

  @override
  String productsInCatalog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits dans le catalogue',
      one: '1 produit dans le catalogue',
      zero: 'Aucun produit dans le catalogue',
    );
    return '$_temp0';
  }

  @override
  String get whichStores => 'Quels types de magasins l\'utilisent';

  @override
  String get whichStoresHint => 'Un magasin choisit un type pour voir ses catégories, et peut toutes les utiliser. Ne cochez rien si tous les magasins l\'utilisent.';

  @override
  String get allStores => 'Tous les magasins';

  @override
  String get allCategories => 'Toutes les catégories';

  @override
  String get kindOfStore => 'Type de magasin';

  @override
  String get withoutCategory => 'Sans catégorie';

  @override
  String get storeCategory => 'Catégorie';

  @override
  String get storeCategoryRequired => 'Choisissez une catégorie';

  @override
  String get placeMenu => 'Menu';

  @override
  String get menuOrderHint => 'Les clients les voient dans cet ordre : faites glisser par la poignée.';

  @override
  String get menuEmpty => 'Aucune catégorie pour l\'instant. Touchez + pour ajouter la première.';

  @override
  String categoryDishes(int count, int available) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plats · disponibles : $available',
      one: '1 plat · disponibles : $available',
      zero: 'Aucun plat pour l\'instant',
    );
    return '$_temp0';
  }

  @override
  String get categoryName => 'Nom de la catégorie';

  @override
  String get categoryNameRequired => 'Écrivez le nom de la catégorie';

  @override
  String get categoryShown => 'Visible par les clients';

  @override
  String get categoryEmpty => 'Aucun plat pour l\'instant. Touchez + pour ajouter le premier.';

  @override
  String get addDish => 'Ajouter un plat';

  @override
  String get editDish => 'Modifier le plat';

  @override
  String get deleteDish => 'Supprimer le plat';

  @override
  String get dishSaved => 'Plat enregistré';

  @override
  String get dishDeleted => 'Plat supprimé';

  @override
  String deleteItemQuestion(String name) {
    return 'Supprimer « $name » ? Les clients ne le verront plus. Les commandes passées le gardent.';
  }

  @override
  String get dishName => 'Nom du plat';

  @override
  String get dishNameRequired => 'Écrivez le nom du plat';

  @override
  String get wholePriceRequired => 'Écrivez un prix entier, de 1 à 99999';

  @override
  String get preparationMinutes => 'Temps de préparation (minutes)';

  @override
  String get preparationMinutesRequired => 'Écrivez les minutes, de 1 à 300';

  @override
  String get searchWords => 'Mots de recherche';

  @override
  String get searchWordsHint => 'Autres façons de l\'écrire : « pitza » pour pizza';

  @override
  String get addSearchWord => 'Ajouter le mot';

  @override
  String get ingredients => 'Ingrédients';

  @override
  String get addIngredient => 'Ajouter l\'ingrédient';

  @override
  String get itemAvailable => 'Disponible';

  @override
  String get saveAndAddAnother => 'Enregistrer et en ajouter un autre';

  @override
  String get menuOptions => 'Options';

  @override
  String get chooseDishOptions => 'Choisir les options de ce plat';

  @override
  String get dishOptionsCaption => 'Comment le plat est servi avec chaque option';

  @override
  String get selectAll => 'Tout sélectionner';

  @override
  String get noOptionsYet => 'Aucune option pour l\'instant : ajoutez-les depuis la page du menu, avec l\'icône des options en haut';

  @override
  String get optionNo => 'Non';

  @override
  String get optionNormal => 'Normal';

  @override
  String get optionExtra => 'Extra';

  @override
  String get optionsEmpty => 'Aucune option pour l\'instant. Ajoutez celles que les plats peuvent avoir, comme Oignons ou Olives, puis cochez-les sur chaque plat.';

  @override
  String optionUsedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sur $count plats',
      one: 'Sur 1 plat',
      zero: 'Sur aucun plat pour l\'instant',
    );
    return '$_temp0';
  }

  @override
  String get deleteOption => 'Supprimer l\'option';

  @override
  String deleteOptionQuestion(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprimer $name ? Elle quitte les $count plats qui l\'ont.',
      one: 'Supprimer $name ? Elle quitte le plat qui l\'a.',
      zero: 'Supprimer $name ?',
    );
    return '$_temp0';
  }

  @override
  String get renameOption => 'Renommer l\'option';

  @override
  String get optionName => 'Nom de l\'option';

  @override
  String get addOption => 'Ajouter l\'option';

  @override
  String get ownerMessage => 'Message au propriétaire';

  @override
  String get ownerMessageRequired => 'Écrivez le message';

  @override
  String get sendMessage => 'Envoyer';

  @override
  String get ownerTold => 'Message envoyé au propriétaire';

  @override
  String get otherProducts => 'Autres produits';

  @override
  String get weightSold => 'Poids vendu';

  @override
  String get otherWeight => 'Autre';

  @override
  String get itemWeight => 'Poids';

  @override
  String get weightSoldHint => 'Un client peut le prendre plusieurs fois : 3 × 500 g font 1,5 kg.';

  @override
  String get fromTheCatalog => 'Dans le catalogue';

  @override
  String get chosenFromCatalog => 'Choisi dans le catalogue';

  @override
  String get barcodeUnknown => 'Absent du catalogue. Écrivez son nom : le code-barres sera gardé avec le produit.';

  @override
  String get clearName => 'Effacer le nom';

  @override
  String get categoriesNotRead => 'Impossible de charger les catégories';

  @override
  String get deleteProduct => 'Supprimer le produit';

  @override
  String get productDeleted => 'Produit supprimé';

  @override
  String gramsAmount(int grams) {
    return '$grams g';
  }

  @override
  String kilogramsAmount(double kilograms) {
    final intl.NumberFormat kilogramsNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String kilogramsString = kilogramsNumberFormat.format(kilograms);

    return '$kilogramsString kg';
  }

  @override
  String pricePerKg(int price, String currency) {
    return '$price $currency le kg';
  }

  @override
  String get priceOfOnePiece => 'Prix de la pièce';

  @override
  String priceOfWeight(String weight) {
    return 'Prix pour $weight';
  }

  @override
  String get noProductsYet => 'Aucun produit pour l\'instant. Touchez + pour ajouter le premier.';

  @override
  String get searchProducts => 'Chercher un produit';

  @override
  String get categoryHidden => 'Masquée aux clients';

  @override
  String get itemUnavailable => 'Indisponible';

  @override
  String get settingMissingItemAnswerMinutesName => 'Temps pour répondre';

  @override
  String get settingMissingItemAnswerMinutesRole => 'Le temps qu\'a le client pour répondre quand le restaurant n\'a pas un plat';

  @override
  String get settingMissingItemAnswerMinutesHelp => 'Quand un restaurant n\'a pas un plat, son client a le choix : continuer sans les articles non disponibles, choisir à nouveau les articles ou annuler. Sans réponse après ce nombre de minutes, la commande est annulée et les deux sont prévenus. Un client qui choisit à nouveau les articles dispose encore de ces minutes, au plus deux fois en tout. Le serveur vérifie toutes les cinq minutes : une annulation peut arriver jusqu\'à cinq minutes plus tard. Un magasin ne demande pas : son client a choisi en passant la commande.';

  @override
  String paidToDeletedPlace(String place) {
    return 'Payé à $place, dont le compte est supprimé';
  }

  @override
  String confirmPaymentToDeletedPlace(String place, String amount, String payer) {
    return '$place a supprimé son compte. Le paiement de $amount par $payer a-t-il bien été reçu ?';
  }

  @override
  String paymentsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paiements à confirmer',
      one: '1 paiement à confirmer',
    );
    return '$_temp0';
  }

  @override
  String get alertCategoryPayments => 'Paiements et messages';

  @override
  String get alertCategoryPaymentsDescription => 'Paiements à confirmer et messages reçus';

  @override
  String get searchSettings => 'Rechercher un paramètre';

  @override
  String get settingsTopicCommissions => 'Commissions';

  @override
  String get settingsTopicDistances => 'Distances et cartes';

  @override
  String get settingsTopicOffers => 'Offres et fidélité';

  @override
  String get settingsTopicContact => 'Contact et liens';

  @override
  String get settingsTopicGeneral => 'Général';

  @override
  String get settingsSectionForEveryone => 'Pour tous';

  @override
  String get settingsSectionAgreed => 'Taux convenus';

  @override
  String get settingsSectionPrice => 'Prix';

  @override
  String get settingsSectionByHour => 'Selon l\'heure';

  @override
  String get settingsSectionRain => 'Sous la pluie';

  @override
  String get settingsSectionDeliveries => 'Livraisons';

  @override
  String get settingsSectionFindingDriver => 'Recherche d\'un livreur';

  @override
  String get settingsSectionExtraForDriver => 'Supplément';

  @override
  String get settingsSectionBonus => 'Bonus de la plateforme';

  @override
  String get settingsSectionNewCustomers => 'Nouveaux clients';

  @override
  String get settingsSectionCustomerDetails => 'Coordonnées du client';

  @override
  String get settingsSectionOrderSize => 'Taille d\'une commande';

  @override
  String get settingsSectionScheduled => 'Commandes programmées';

  @override
  String get settingsSectionMissingDish => 'Plat manquant';

  @override
  String get settingsSectionLate => 'Commandes en retard';

  @override
  String get settingsSectionHowFar => 'Jusqu\'où';

  @override
  String get settingsSectionNoRoute => 'Durée estimée';

  @override
  String get settingsSectionMap => 'Carte';

  @override
  String get settingsSectionRoads => 'Distances routières (Mapbox)';

  @override
  String get settingsSectionLoyalty => 'Points de fidélité';

  @override
  String get settingsSectionBirthday => 'Cadeau d\'anniversaire';

  @override
  String get settingsSectionCoupons => 'Coupons sur une commande';

  @override
  String get settingsSectionBestSellers => 'Meilleures ventes';

  @override
  String get settingsSectionContactDetails => 'Coordonnées';

  @override
  String get settingsSectionLegal => 'Pages légales';

  @override
  String get settingsSectionDownload => 'Téléchargement de l\'application client';

  @override
  String get settingsSectionCodes => 'Codes par e-mail';

  @override
  String get settingsSectionCustomerAccounts => 'Comptes des clients';

  @override
  String get settingsSectionCountry => 'Pays';

  @override
  String get settingsSectionOther => 'Autres';

  @override
  String get settingNone => 'Aucun';

  @override
  String get settingNever => 'Jamais';

  @override
  String get settingNoLimit => 'Sans limite';

  @override
  String get kmPerHourAbbr => 'km/h';

  @override
  String get secondsAbbr => 's';

  @override
  String daysUnit(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours',
      one: 'jour',
    );
    return '$_temp0';
  }

  @override
  String get enterNumber => 'Entrez un nombre';

  @override
  String get enterPointAmounts => 'Entrez des nombres entiers séparés par des virgules, par exemple 100, 200, 500';

  @override
  String get settingGooglePlayUrlName => 'Lien Google Play';

  @override
  String get settingGooglePlayUrlRole => 'L\'application client sur Google Play';

  @override
  String get settingGooglePlayUrlHelp => 'La page de l\'application client sur Google Play. Une fois le lien renseigné, la page d\'accueil du site affiche un bouton Google Play. Laissez-le vide tant que l\'application n\'est pas publiée, pour n\'envoyer personne vers une page qui n\'existe pas.';

  @override
  String get settingCustomerApkPathName => 'Fichier de l\'application client (APK)';

  @override
  String get settingCustomerApkPathRole => 'Ce que téléchargent le bouton du site et le bouton de mise à jour de l\'application';

  @override
  String get settingCustomerApkPathHelp => 'L\'emplacement du fichier de l\'application client sur le serveur, par exemple downloads/Hanya.apk : seul un fichier du dossier downloads est accepté, et les visiteurs l\'enregistrent sous ce nom. Le site affiche son bouton de téléchargement dès que le fichier s\'y trouve.';

  @override
  String get homeDailyWork => 'Au quotidien';

  @override
  String get homeOffers => 'Offres';

  @override
  String get homePlaces => 'Commerces et produits';

  @override
  String get homePlatform => 'Plateforme';

  @override
  String get homeMyApp => 'Mon application';

  @override
  String get itemWeightOptional => 'Poids total emballé (facultatif)';

  @override
  String get itemTotalWeight => 'Poids total avec emballage';

  @override
  String itemWeightInvalid(int kilograms) {
    return 'Écrivez un poids de 1 g à $kilograms kg';
  }

  @override
  String get kilogramsAbbr => 'kg';

  @override
  String get gramsAbbr => 'g';

  @override
  String get settingsSectionWeight => 'Poids d\'une commande';

  @override
  String get settingWeightLimitEnabledName => 'Limiter ce que porte un livreur';

  @override
  String get settingWeightLimitEnabledRole => 'Une livraison ne va qu\'aux livreurs qui peuvent porter son poids';

  @override
  String get settingWeightLimitEnabledHelp => 'Chaque plat et chaque produit a un poids, et chaque livreur un maximum qu\'il peut porter dans une commande. Seuls les livreurs qui peuvent porter une commande en sont avertis, la voient et peuvent l\'accepter. Une commande trop lourde pour tous les livreurs disponibles n\'est pas passée, et le client lit pourquoi. Un plat ou un produit nouveau ou modifié doit alors avoir son poids : une application Restaurant ou Store pas encore mise à jour ne peut pas en ajouter. Les limites du nombre de plats et de produits ne valent plus que pour les commandes à emporter et sur place. Désactivé, chaque commande est proposée à tous les livreurs.';

  @override
  String get settingDefaultDriverMaxWeightKgName => 'Le plus que porte un livreur';

  @override
  String get settingDefaultDriverMaxWeightKgRole => 'Dans une commande, pour un livreur sans limite propre';

  @override
  String get settingDefaultDriverMaxWeightKgHelp => 'La commande la plus lourde proposée à un livreur à qui vous n\'avez donné aucune limite propre, en kilogrammes. Ceux qui ont une voiture peuvent avoir plus : écrivez-le pour chacun dans les limites de poids des livreurs. Chaque commande compte seule : un livreur qui en a trois peut porter trois fois plus.';

  @override
  String get settingDefaultItemWeightGramsName => 'Poids d\'un article sans poids';

  @override
  String get settingDefaultItemWeightGramsRole => 'Ce que compte un plat ou un produit tant que son poids n\'est pas écrit';

  @override
  String get settingDefaultItemWeightGramsHelp => 'Les plats et les produits ajoutés avant les poids n\'en ont pas. Chacun compte pour ce nombre de grammes tant que son restaurant, son magasin ou vous n\'avez pas écrit le sien. Un produit vendu au poids compte toujours pour le poids auquel il est vendu.';

  @override
  String get driverWeightLimits => 'Limites de poids des livreurs';

  @override
  String get driverWeightLimitsEntryHint => 'Ce que chacun peut porter : en scooter, en voiture…';

  @override
  String get driverWeightLimitsHelp => 'Une commande plus lourde que la limite d\'un livreur ne lui est pas proposée. Un livreur sans limite propre a la limite générale. Les limites comptent tant que « Limiter ce que porte un livreur » est activé.';

  @override
  String weightLimitGeneral(String kg) {
    return 'Limite générale · $kg kg';
  }

  @override
  String weightLimitOwn(String kg) {
    return 'Limite propre · $kg kg';
  }

  @override
  String useGeneralWeightLimit(String kg) {
    return 'Appliquer la limite générale ($kg kg)';
  }

  @override
  String get weightLimitLabel => 'Maximum par commande (kg)';

  @override
  String get weightLimitInvalid => 'Saisissez des kilogrammes entiers, de 1 à 1000';

  @override
  String get ingredientsEmpty => 'Aucun ingrédient pour l\'instant. Ajoutez ceux des plats, comme Tomate ou Poulet, puis cochez-les sur chaque plat.';

  @override
  String get ingredientName => 'Nom de l\'ingrédient';

  @override
  String get renameIngredient => 'Renommer l\'ingrédient';

  @override
  String get deleteIngredient => 'Supprimer l\'ingrédient';

  @override
  String deleteIngredientQuestion(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprimer $name ? Il quitte les $count plats qui l\'ont.',
      one: 'Supprimer $name ? Il quitte le plat qui l\'a.',
      zero: 'Supprimer $name ?',
    );
    return '$_temp0';
  }

  @override
  String ingredientOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Indisponible : ces plats ne peuvent pas être commandés',
      one: 'Indisponible : ce plat ne peut pas être commandé',
    );
    return '$_temp0';
  }

  @override
  String get chooseDishIngredients => 'Choisir les ingrédients de ce plat';

  @override
  String get noIngredientsYet => 'Aucun ingrédient pour l\'instant : ajoutez-les depuis la page du menu, avec l\'icône des ingrédients en haut';

  @override
  String dishMissing(String names) {
    return 'Indisponible, il manque : $names';
  }

  @override
  String get messages => 'Messages';

  @override
  String unreadMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages non lus',
      one: '1 message non lu',
    );
    return '$_temp0';
  }

  @override
  String get messagesEmpty => 'Aucun message pour le moment';

  @override
  String get writeMessage => 'Écrivez un message';

  @override
  String get messageNewsOnly => 'Infos sur le service seulement, pas d\'offres';

  @override
  String get newMessage => 'Nouveau message';

  @override
  String get messageTo => 'Envoyer à';

  @override
  String get onePerson => 'Une personne';

  @override
  String get choosePerson => 'Choisir une personne';

  @override
  String get noPersonFound => 'Aucune personne trouvée';

  @override
  String get allCustomers => 'Tous les clients';

  @override
  String get allDrivers => 'Tous les livreurs';

  @override
  String get allRestaurants => 'Tous les restaurants';

  @override
  String get allOperators => 'Tous les opérateurs';

  @override
  String get sendMessageQuestion => 'Envoyer ce message ?';

  @override
  String get messageCannotBeTakenBack => 'Il ne pourra pas être retiré.';

  @override
  String get messageSent => 'Message envoyé';

  @override
  String get leaveUnsentQuestion => 'Quitter sans envoyer ce message ?';

  @override
  String get restaurants => 'Restaurants';

  @override
  String get stores => 'Magasins';

  @override
  String get operators => 'Opérateurs';

  @override
  String get productVerified => 'Vérifié';

  @override
  String get productNotVerified => 'Non vérifié';

  @override
  String get productToFinish => 'À compléter';

  @override
  String get productRemoved => 'Retiré';

  @override
  String get withoutPhoto => 'Sans photo';

  @override
  String get withoutBrand => 'Sans marque';

  @override
  String get withoutSize => 'Sans format';

  @override
  String get withoutName => 'Sans nom';

  @override
  String get productNameHint => 'Comme sur l\'emballage';

  @override
  String get brandOptional => 'Marque (facultatif)';

  @override
  String get sizeOptional => 'Format (facultatif)';

  @override
  String get nameInArabicOptional => 'Nom en arabe (facultatif)';

  @override
  String customersWillRead(String label) {
    return 'Les clients liront : $label';
  }

  @override
  String valueBefore(String value) {
    return 'Avant : $value';
  }

  @override
  String get barcodeNotRight => 'Ce code-barres n\'est pas correct : vérifiez ses chiffres';

  @override
  String get barcodeOfOneShop => 'Un magasin imprime ce code pour lui-même : laissez le code-barres vide';

  @override
  String get whyTakeItOff => 'Pourquoi le retirer du catalogue ?';

  @override
  String get removalWrong => 'Fiche erronée';

  @override
  String get removalNotSold => 'N\'est plus vendu';

  @override
  String get removalDuplicate => 'En double';

  @override
  String get removalRequired => 'Choisissez une raison';

  @override
  String productSource(String source) {
    return 'Provenance : $source';
  }

  @override
  String get stockList => 'Liste de stock';

  @override
  String get typedByHand => 'Saisi à la main';

  @override
  String verifiedOn(String day) {
    return 'Vérifié le $day';
  }

  @override
  String get scan => 'Scanner';

  @override
  String get torch => 'Lampe';

  @override
  String get typeDigits => 'Saisir les chiffres';

  @override
  String get pointAtBarcode => 'Visez un code-barres';

  @override
  String get tapToScanAgain => 'Touchez pour continuer à scanner';

  @override
  String get cameraRefused => 'L\'appareil photo n\'est pas autorisé. Vous pouvez saisir les chiffres.';

  @override
  String get allowCamera => 'Autoriser l\'appareil photo';

  @override
  String get cameraUnavailable => 'L\'appareil photo n\'est pas disponible. Vous pouvez saisir les chiffres.';

  @override
  String productsChecked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits vérifiés',
      one: '1 produit vérifié',
      zero: 'Rien de vérifié',
    );
    return '$_temp0';
  }

  @override
  String get startVisit => 'Commencer une visite';

  @override
  String get notInCatalog => 'Absent du catalogue';

  @override
  String get shopOwnCode => 'Un magasin imprime ce code pour lui-même : le catalogue ne le garde pas.';

  @override
  String get alreadyChecked => 'Déjà vérifié';

  @override
  String get itIsRight => 'C\'est correct';

  @override
  String get correctProduct => 'Corriger';

  @override
  String get finishLater => 'Compléter plus tard';

  @override
  String get skipProduct => 'Passer';

  @override
  String get addToCatalog => 'Ajouter';

  @override
  String get addWithoutBarcode => 'Ajouter sans code-barres';

  @override
  String get notKeptOnPhone => 'Le téléphone n\'a pas pu l\'enregistrer. Libérez de l\'espace, puis réessayez.';

  @override
  String get downloadCatalogFirst => 'Téléchargez le catalogue une fois, avec Internet. Ensuite, le scan fonctionne sans connexion.';

  @override
  String get download => 'Télécharger';

  @override
  String productsReceived(int count) {
    return 'Produits reçus : $count';
  }

  @override
  String get sameProductQuestion => 'Est-ce le même produit ?';

  @override
  String twinInCatalog(String product) {
    return '« $product » est déjà dans le catalogue.';
  }

  @override
  String twinBarcodeReplaced(String barcode) {
    return 'Si c\'est le même, le nouveau code-barres remplace $barcode.';
  }

  @override
  String get sameProduct => 'Le même';

  @override
  String get anotherProduct => 'Un autre';

  @override
  String get toSend => 'À envoyer';

  @override
  String checksToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vérifications à envoyer',
      one: '1 vérification à envoyer',
      zero: 'Tout est envoyé',
    );
    return '$_temp0';
  }

  @override
  String get refusedByServer => 'Refusées par le serveur';

  @override
  String checksInReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vérifications attendent une décision',
      one: '1 vérification attend une décision',
    );
    return '$_temp0';
  }

  @override
  String catalogUpdatedOn(String when) {
    return 'Catalogue mis à jour : $when';
  }

  @override
  String get sendNow => 'Envoyer maintenant';

  @override
  String signInToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reconnectez-vous pour envoyer $count vérifications.',
      one: 'Reconnectez-vous pour envoyer 1 vérification.',
      zero: 'Reconnectez-vous pour mettre à jour le catalogue.',
    );
    return '$_temp0';
  }

  @override
  String get serverNotNow => 'Le serveur ne répond pas pour le moment. Un nouvel essai se fera tout seul.';

  @override
  String get visit => 'Visite';

  @override
  String get visitPlace => 'Nom du magasin';

  @override
  String get visitPlaceRequired => 'Écrivez le nom du magasin';

  @override
  String get cityOptional => 'Ville (facultatif)';

  @override
  String get addressOptional => 'Adresse (facultatif)';

  @override
  String get noteOptional => 'Remarque (facultatif)';

  @override
  String get finishVisit => 'Terminer la visite';

  @override
  String get visitScanned => 'Scannés';

  @override
  String get resultConfirmed => 'Corrects';

  @override
  String get resultCorrected => 'Corrigés';

  @override
  String get resultAdded => 'Ajoutés';

  @override
  String get photosTaken => 'Photos prises';

  @override
  String get deleteCheckQuestion => 'Supprimer cette vérification ? Ce que vous y avez écrit sera perdu.';

  @override
  String get scanWithoutInternet => 'Scanner sans Internet';

  @override
  String checksStayOnPhone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vérifications ne sont pas encore envoyées. Elles restent sur ce téléphone et partiront quand vous vous reconnecterez.',
      one: '1 vérification n\'est pas encore envoyée. Elle reste sur ce téléphone et partira quand vous vous reconnecterez.',
    );
    return '$_temp0';
  }

  @override
  String get toReview => 'À valider';

  @override
  String get nothingToReview => 'Rien n\'attend de décision';

  @override
  String get checks => 'Vérifications';

  @override
  String get allChecks => 'Toutes les vérifications';

  @override
  String get noChecks => 'Aucune vérification pour le moment';

  @override
  String get oneCheck => 'Vérification';

  @override
  String get productHistory => 'Historique';

  @override
  String get checkConfirmed => 'Confirmé';

  @override
  String get checkCorrected => 'Corrigé';

  @override
  String get checkAdded => 'Ajouté';

  @override
  String get checkRefused => 'Refusée';

  @override
  String get changedMeanwhile => 'Quelqu\'un d\'autre a modifié ce produit depuis cette vérification.';

  @override
  String get waitsForManager => 'Les vérifications de cette personne attendent un responsable.';

  @override
  String catalogSays(String value) {
    return 'Dans le catalogue : $value';
  }

  @override
  String checkSays(String value) {
    return 'Cette vérification : $value';
  }

  @override
  String get accept => 'Accepter';

  @override
  String get checkTaken => 'Le catalogue est à jour';

  @override
  String get checkLeft => 'Refusée : le catalogue reste tel quel';

  @override
  String get notTaken => 'Non retenu';

  @override
  String checkAcceptedBy(String name, String when) {
    return 'Acceptée par $name · $when';
  }

  @override
  String checkRefusedBy(String name, String when) {
    return 'Refusée par $name · $when';
  }

  @override
  String get productBrand => 'Marque';

  @override
  String get productSize => 'Format';

  @override
  String get productWeight => 'Poids';

  @override
  String get productBarcode => 'Code-barres';

  @override
  String get productPhoto => 'Photo';

  @override
  String get catalogProgress => 'Avancement';

  @override
  String verifiedOf(String verified, String total) {
    return '$verified vérifiés sur $total';
  }

  @override
  String get verifiedLack => 'Ce qui manque aux produits vérifiés';

  @override
  String get productSources => 'Provenance';

  @override
  String get visits => 'Visites';

  @override
  String get noVisits => 'Aucune visite pour le moment';

  @override
  String get visitGoesOn => 'En cours';

  @override
  String get isPhotoRight => 'La photo est-elle bonne aussi ?';

  @override
  String get isPhotoRightHelp => 'Les magasins et les clients la verront : le bon produit, net et seul.';

  @override
  String get keepPhoto => 'Garder cette photo';

  @override
  String get newPhoto => 'En prendre une autre';
}
