import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppL10nFr extends AppL10n {
  AppL10nFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'VoceChat';

  @override
  String get appLoadingSlowTitle => 'Le chargement prend plus de temps que prévu';

  @override
  String get appLoadingSlowBody => 'Nous essayons toujours de charger l’application. Vous pouvez patienter ou réessayer. Vos comptes enregistrés ne seront pas supprimés.';

  @override
  String get appRecoveryTitle => 'Impossible d’afficher cette page';

  @override
  String get appRecoveryBody => 'Une erreur est survenue lors du chargement de l’interface. Réessayez. Vos comptes enregistrés ne seront pas supprimés.';

  @override
  String get actionCancel => 'Annuler';

  @override
  String get actionOpen => 'Ouvrir';

  @override
  String get actionChange => 'Changer';

  @override
  String get actionContact => 'Contacter';

  @override
  String get actionEdit => 'Modifier';

  @override
  String get actionSend => 'Envoyer';

  @override
  String get actionSearch => 'Rechercher';

  @override
  String get actionMore => 'Plus';

  @override
  String get actionRetry => 'Réessayer';

  @override
  String get chatToolPin => 'Épinglé';

  @override
  String get chatActionReact => 'Ajouter une réaction';

  @override
  String get chatActionReply => 'Répondre';

  @override
  String get chatActionEdit => 'Modifier';

  @override
  String get chatActionDelete => 'Supprimer';

  @override
  String get chatEditMarker => '(modifié)';

  @override
  String chatReplyingTo(String name) {
    return 'Réponse à $name';
  }

  @override
  String get chatDeleteConfirmTitle => 'Supprimer le message ?';

  @override
  String get chatDeleteConfirmBody => 'Cette action est irréversible.';

  @override
  String get chatEditCancel => 'Annuler';

  @override
  String get chatEditSave => 'Enregistrer';

  @override
  String get chatFileDetailsTitle => 'Détails du fichier';

  @override
  String get chatFileNameLabel => 'Nom';

  @override
  String chatEditFailed(String error) {
    return 'Modification échouée : $error';
  }

  @override
  String chatDeleteFailed(String error) {
    return 'Suppression échouée : $error';
  }

  @override
  String chatReplyFailed(String error) {
    return 'Réponse échouée : $error';
  }

  @override
  String get chatReplyDeleted => 'Ce message a été supprimé.';

  @override
  String get chatReplyVoiceMessage => '[Message vocal]';

  @override
  String get chatToolSaved => 'Enregistré';

  @override
  String get chatToolMembers => 'Membres';

  @override
  String get chatToolEmpty => 'Aucun contenu pour le moment.';

  @override
  String get chatToolPinEmpty => 'Aucun message épinglé.';

  @override
  String get chatToolSavedEmpty => 'Aucun message enregistré.';

  @override
  String get chatToolMembersEmpty => 'Aucun membre.';

  @override
  String get chatToolUnpin => 'Désépingler';

  @override
  String get chatToolRemoveFav => 'Retirer';

  @override
  String get chatToolPinFail => 'Épinglage échoué';

  @override
  String get chatToolUnpinFail => 'Désépinglage échoué';

  @override
  String get chatToolSaveFail => 'Enregistrement échoué';

  @override
  String get chatToolRemoveFavFail => 'Suppression échouée';

  @override
  String get chatToolSavedAdded => 'Enregistré';

  @override
  String get chatToolPinAdded => 'Épinglé';

  @override
  String get chatToolUnpinned => 'Désépinglé';

  @override
  String get chatSearchHint => 'Rechercher des messages';

  @override
  String get chatSearchEmpty => 'Aucun message correspondant.';

  @override
  String get navChats => 'Discussions';

  @override
  String get navContacts => 'Contacts';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get navSaved => 'Enregistrés';

  @override
  String get comingSoon => 'Bientôt disponible';

  @override
  String get actionBack => 'Retour';

  @override
  String get actionClose => 'Fermer';

  @override
  String get memberRoleOwner => 'Propriétaire';

  @override
  String get tooltipDownload => 'Télécharger';

  @override
  String get downloadSaved => 'Saved';

  @override
  String get downloadFailed => 'Download failed';

  @override
  String get tooltipZoomIn => 'Zoomer';

  @override
  String get tooltipZoomOut => 'Dézoomer';

  @override
  String get tooltipFullscreen => 'Plein écran';

  @override
  String get tooltipExitFullscreen => 'Quitter le plein écran';

  @override
  String get tooltipShowPassword => 'Afficher le mot de passe';

  @override
  String get tooltipHidePassword => 'Masquer le mot de passe';

  @override
  String get reactionDeletedUser => 'Utilisateur supprimé';

  @override
  String reactionTooltipMany(String names, int count, String emoji) {
    return '$names et $count autres ont réagi avec $emoji';
  }

  @override
  String reactionTooltipFew(String names, String emoji) {
    return '$names a réagi avec $emoji';
  }

  @override
  String get expiredImageTitle => 'Image introuvable';

  @override
  String get expiredImageBody => 'L\'image a expiré ou a été supprimée';

  @override
  String get expiredVideoTitle => 'Vidéo introuvable';

  @override
  String get expiredVideoBody => 'La vidéo a expiré ou a été supprimée';

  @override
  String get expiredAudioTitle => 'Audio introuvable';

  @override
  String get expiredAudioBody => 'L\'audio a expiré ou a été supprimé';

  @override
  String get expiredFileTitle => 'Fichier introuvable';

  @override
  String get expiredFileBody => 'Le fichier a expiré ou a été supprimé';

  @override
  String get mediaLoadFailedRetry => 'Failed to load — tap to retry';

  @override
  String get mediaLikelyIncompatible => 'This device can\'t play this video format. Try downloading it instead.';

  @override
  String get featureUnavailable => 'Cette fonctionnalité n\'est pas encore disponible';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsGroupGeneral => 'général';

  @override
  String get settingsGroupAbout => 'à propos';

  @override
  String get settingsMyAccount => 'Mon compte';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsStorage => 'Stockage et données';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get settingsLogout => 'Se déconnecter';

  @override
  String get settingsLogoutConfirmTitle => 'Se déconnecter ?';

  @override
  String get settingsLogoutConfirmContent => 'Vous devrez vous reconnecter pour accéder à ce serveur.';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteAccountConfirmTitle => 'Delete this account?';

  @override
  String get settingsDeleteAccountConfirmContent => 'This permanently deletes your account from this server. This action cannot be undone.';

  @override
  String get settingsSwitchAccount => 'Switch account';

  @override
  String get accountSwitcherTitle => 'Accounts';

  @override
  String get accountSwitcherAddAccount => 'Add account';

  @override
  String get accountSwitcherLogoutAll => 'Log out';

  @override
  String get accountSwitcherRemoveConfirmTitle => 'Remove this account?';

  @override
  String get accountSwitcherRemoveConfirmBody => 'This removes the saved sign-in and cached messages for this account on this device.';

  @override
  String get accountSwitcherRemove => 'Remove';

  @override
  String get accountSwitcherSignedOut => 'Signed out';

  @override
  String get accountSwitcherSwitchFailed => 'Couldn\'t sign in to that account — please log in again.';

  @override
  String get accountEmail => 'Email';

  @override
  String get accountUsername => 'Nom d\'utilisateur';

  @override
  String get accountPassword => 'Mot de passe';

  @override
  String get accountPasswordMasked => '*********';

  @override
  String get notificationsPush => 'Notifications push';

  @override
  String get notificationsPushSubtitle => 'Soyez informé des nouveaux messages et des mentions.';

  @override
  String get notificationsSound => 'Sons de notification';

  @override
  String get notificationsSoundSubtitle => 'Jouer un son à la réception d\'un message.';

  @override
  String get notificationsMentionsOnly => 'Mentions uniquement';

  @override
  String get notificationsMentionsOnlySubtitle => 'Ne notifier que pour les @mentions.';

  @override
  String get appearanceTheme => 'THÈME';

  @override
  String get appearanceLight => 'Clair';

  @override
  String get appearanceSystem => 'Système par défaut';

  @override
  String get appearanceDark => 'Sombre';

  @override
  String get appearanceFontSize => 'Taille du texte';

  @override
  String get appearanceFontSizeDescription => 'Faites glisser le curseur pour ajuster la taille du texte dans l’application. Les modifications sont enregistrées automatiquement.';

  @override
  String get appearanceFontSizePreview => 'Choisissez une taille confortable pour lire et discuter.';

  @override
  String appearanceFontSizeDefault(int percent) {
    return '$percent% (Par défaut)';
  }

  @override
  String appearanceFontSizeValue(int percent) {
    return '$percent%';
  }

  @override
  String get appearanceFontSizeReset => 'Rétablir par défaut';

  @override
  String get appearanceFontSizeSaveFailed => 'Impossible d’enregistrer la taille du texte. Réessayez.';

  @override
  String get appearanceLanguage => 'LANGUE';

  @override
  String get languageSystem => 'Système par défaut';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageChinese => '简体中文';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languagePortuguese => 'Português';

  @override
  String get storageUsage => 'Utilisation du stockage';

  @override
  String get storageAutoDownload => 'Téléchargement auto des médias';

  @override
  String get storageWifiOnly => 'Wi-Fi uniquement';

  @override
  String get storageClearCache => 'Vider le cache';

  @override
  String get storageClearCacheConfirmTitle => 'Vider le cache ?';

  @override
  String get storageClearCacheConfirmBody => 'Cela supprime les messages et images mis en cache localement. Ils seront retéléchargés si nécessaire.';

  @override
  String get storageClearCacheConfirm => 'Vider';

  @override
  String get storageCacheCleared => 'Cache vidé';

  @override
  String get aboutAppVersion => 'Version de l\'application';

  @override
  String get aboutServerVersion => 'Version du serveur';

  @override
  String get aboutWebsite => 'Site web';

  @override
  String get aboutReportBug => 'Signaler un bug';

  @override
  String get aboutReportBugSubtitle => 'Aidez-nous à améliorer VoceChat.';

  @override
  String get loginWelcomeBack => 'Bon retour';

  @override
  String get loginEmail => 'Email';

  @override
  String get loginEmailRequired => 'L\'email est requis';

  @override
  String get loginEmailInvalid => 'Saisissez une adresse email valide';

  @override
  String get loginPassword => 'Mot de passe';

  @override
  String get loginPasswordRequired => 'Le mot de passe est requis';

  @override
  String get loginPasswordTooShort => 'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get loginForgotPassword => 'Mot de passe oublié ?';

  @override
  String get loginRememberMe => 'Se souvenir du mot de passe';

  @override
  String get loginSignIn => 'Se connecter';

  @override
  String get loginMagicLink => 'Utiliser un lien magique';

  @override
  String get loginPasskey => 'Se connecter avec une clé d\'accès';

  @override
  String get loginSwitchServer => 'Changer de serveur';

  @override
  String get loginNoAccount => 'Vous n\'avez pas de compte ? ';

  @override
  String get loginSignUp => 'S\'inscrire';

  @override
  String get loginErrorInvalidCredentials => 'Email ou mot de passe incorrect';

  @override
  String get loginErrorAccountFrozen => 'Ce compte a été gelé. Contactez votre administrateur.';

  @override
  String get loginErrorNotInvited => 'Aucun compte associé trouvé. Demandez un lien d\'invitation à un administrateur.';

  @override
  String get loginErrorMethodNotSupported => 'Cette méthode de connexion n\'est pas prise en charge par le serveur.';

  @override
  String get loginErrorCannotReachServer => 'Impossible d\'atteindre le serveur. Vérifiez votre réseau ou l\'URL du serveur.';

  @override
  String get registerTitle => 'Créer un compte';

  @override
  String get registerHeader => 'Rejoignez la conversation';

  @override
  String get registerSubtitle => 'Renseignez vos informations pour commencer.';

  @override
  String get registerName => 'Nom complet';

  @override
  String get registerNameRequired => 'Le nom est requis';

  @override
  String get registerNameTooShort => 'Le nom doit contenir au moins 2 caractères';

  @override
  String get registerEmailRequired => 'L\'email est requis';

  @override
  String get registerEmailInvalid => 'Saisissez un email valide';

  @override
  String get registerPasswordRequired => 'Le mot de passe est requis';

  @override
  String get registerPasswordTooShort => 'Au moins 6 caractères requis';

  @override
  String get registerConfirmPassword => 'Confirmer le mot de passe';

  @override
  String get registerConfirmRequired => 'Veuillez confirmer votre mot de passe';

  @override
  String get registerConfirmMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get registerCreate => 'Créer un compte';

  @override
  String get registerMagicLink => 'Envoyer un lien d\'invitation à la place';

  @override
  String get registerEmailFirst => 'Veuillez d\'abord saisir votre email';

  @override
  String get registerInvitationSent => 'Lien d\'invitation envoyé';

  @override
  String get registerHaveAccount => 'Vous avez déjà un compte ? ';

  @override
  String get registerInviteRequiresEmailConfirmation => 'This server requires email confirmation for invited signups, which isn\'t supported yet. Please ask your admin for help.';

  @override
  String get serverPickerTitle => 'Sélectionner un serveur';

  @override
  String get serverPickerEmptyTitle => 'Connectez-vous à un serveur VoceChat';

  @override
  String get serverPickerEmptySubtitle => 'Ajoutez un serveur pour commencer à discuter avec votre équipe.';

  @override
  String get serverPickerAddFirst => 'Ajouter votre premier serveur';

  @override
  String get serverPickerAdd => 'Ajouter un serveur';

  @override
  String get serverPickerContinue => 'Continuer';

  @override
  String get serverPickerUseInviteLink => 'Use invitation link';

  @override
  String get serverRemove => 'Remove server';

  @override
  String get serverRemoveConfirmTitle => 'Remove this server?';

  @override
  String serverRemoveConfirmBody(String name, String url) {
    return 'Remove $name ($url) and its saved accounts and sign-in details from this device? You can add the server again later.';
  }

  @override
  String get serverAddTitle => 'Ajouter un serveur';

  @override
  String get serverUrl => 'URL du serveur';

  @override
  String get serverUrlHint => 'https://chat.example.com';

  @override
  String get serverUrlRequired => 'L\'URL est requise';

  @override
  String get serverUrlMustHttps => 'Doit commencer par http:// ou https://';

  @override
  String get serverTesting => 'Test en cours…';

  @override
  String get serverTestConnection => 'Tester la connexion';

  @override
  String get serverTestSuccess => 'Connexion réussie';

  @override
  String get serverTestFailed => 'Impossible de se connecter au serveur';

  @override
  String get serverSave => 'Enregistrer et continuer';

  @override
  String get inviteLinkSheetTitle => 'Join with invitation link';

  @override
  String get inviteLinkHint => 'Paste your invitation link here';

  @override
  String get inviteLinkRequired => 'Please paste an invitation link';

  @override
  String get inviteLinkPasteFromClipboard => 'Paste from clipboard';

  @override
  String get inviteLinkInvalid => 'This doesn\'t look like a valid invitation link';

  @override
  String get inviteLinkExpired => 'This invitation link has expired or already been used';

  @override
  String get inviteLinkCheckFailed => 'Couldn\'t verify the invitation link. Check your network and try again.';

  @override
  String get inviteLinkContinue => 'Continue';

  @override
  String get chatListSearch => 'Rechercher...';

  @override
  String get chatListNewChat => 'Nouvelle discussion';

  @override
  String get chatListLoading => 'Chargement des discussions…';

  @override
  String get chatListUpdating => 'Mise à jour…';

  @override
  String get chatListEmpty => 'Aucune conversation pour le moment';

  @override
  String chatListNoResults(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get chatListSelectTitle => 'Sélectionnez une conversation';

  @override
  String get chatListSelectSubtitle => 'Choisissez une discussion dans le panneau de gauche pour envoyer un message';

  @override
  String get chatListPin => 'Épingler en haut';

  @override
  String get chatListUnpin => 'Désépingler';

  @override
  String chatListPinFailed(String error) {
    return 'Épinglage échoué : $error';
  }

  @override
  String chatListUnpinFailed(String error) {
    return 'Désépinglage échoué : $error';
  }

  @override
  String get timeJustNow => 'à l\'instant';

  @override
  String timeMinutesAgo(int count) {
    return 'il y a $count min';
  }

  @override
  String timeHoursAgo(int count) {
    return 'il y a $count h';
  }

  @override
  String timeDaysAgo(int count) {
    return 'il y a $count j';
  }

  @override
  String get contactsSearch => 'Rechercher...';

  @override
  String get contactsAdd => 'Ajouter un contact';

  @override
  String get contactsLoading => 'Chargement des contacts…';

  @override
  String get contactsEmpty => 'Aucun contact trouvé';

  @override
  String contactsSectionBot(int count) {
    return 'BOT - $count';
  }

  @override
  String contactsSectionContact(int count) {
    return 'CONTACT - $count';
  }

  @override
  String get contactsSelectTitle => 'Sélectionnez un contact';

  @override
  String get contactsSelectSubtitle => 'Choisissez une personne dans la liste pour voir son profil';

  @override
  String get contactsMessage => 'Message';

  @override
  String get contactsCall => 'Appeler';

  @override
  String get chatLoadingMessages => 'Chargement des messages…';

  @override
  String get chatStatusOnline => 'En ligne';

  @override
  String get chatStatusOffline => 'Hors ligne';

  @override
  String get chatGroupIntro => 'Présentez-vous à la communauté !';

  @override
  String get chatEmpty => 'Aucun message pour le moment';

  @override
  String chatSendFailed(String error) {
    return 'Envoi échoué : $error';
  }

  @override
  String chatMessagePlaceholderChannel(String name) {
    return 'Message #$name';
  }

  @override
  String chatMessagePlaceholderUser(String name) {
    return 'Message à $name';
  }

  @override
  String get chatPinned => 'épinglé';

  @override
  String get chatUnsupported => '[message non pris en charge]';

  @override
  String get chatOpenLinkFailed => 'Impossible d’ouvrir le lien. Réessayez ou copiez-le dans votre navigateur.';

  @override
  String get chatMarkdown => 'Markdown';

  @override
  String get chatAttach => 'Joindre';

  @override
  String get chatVoiceMessage => 'Message vocal';

  @override
  String get chatVideoMessage => 'Message vidéo';

  @override
  String get chatVoiceRecording => 'Enregistrement du message vocal';

  @override
  String get chatVoiceRecordingCancel => 'Annuler';

  @override
  String get chatVoiceRecordingSend => 'Envoyer';

  @override
  String get chatRecordingPermissionDenied => 'Permission refusée — activez l\'accès au micro/caméra dans les paramètres système';

  @override
  String get chatPhotoPermissionDenied => 'Permission denied — enable photo library access in system settings';

  @override
  String get chatAttachOpenFiles => 'Files';

  @override
  String get chatAttachCamera => 'Camera';

  @override
  String chatAttachSend(int count) {
    return 'Send ($count)';
  }

  @override
  String chatDropOverlayTitle(String name) {
    return 'Envoyer à $name';
  }

  @override
  String get chatDropOverlayHint => 'Déposez des fichiers ici pour les envoyer';

  @override
  String get chatMessageUnavailable => 'Ce message n’est plus disponible ou n’a pas pu être chargé.';

  @override
  String get chatEmoji => 'Emoji';

  @override
  String chatUserFallback(int uid) {
    return 'Utilisateur $uid';
  }

  @override
  String chatGroupFallback(int gid) {
    return 'Groupe $gid';
  }

  @override
  String get previewFile => '[Fichier]';

  @override
  String get previewVoice => '[Vocal]';

  @override
  String get previewArchive => '[Archive]';

  @override
  String get previewImage => '[Image]';

  @override
  String get previewReaction => '[Réaction]';

  @override
  String errorPrefix(String message) {
    return 'Erreur : $message';
  }

  @override
  String get errorRequestFailed => 'La requête a échoué';

  @override
  String get authKickedFromOtherDevice => 'Déconnecté : votre compte vient de se connecter sur un autre appareil.';

  @override
  String get authAccountDeleted => 'Votre compte a été supprimé.';

  @override
  String get authPasswordChanged => 'Votre mot de passe a été modifié. Veuillez vous reconnecter.';

  @override
  String get authSessionEnded => 'Votre session a expiré. Veuillez vous reconnecter.';

  @override
  String get chatListMarkRead => 'Marquer comme lu';

  @override
  String get chatListMute => 'Muet';

  @override
  String get chatListUnmute => 'Réactiver le son';

  @override
  String get chatListHide => 'Masquer';

  @override
  String get chatListLeave => 'Quitter le canal';

  @override
  String get chatListMarkReadDone => 'Marqué comme lu';

  @override
  String get chatListMuteDone => 'Muet activé';

  @override
  String get chatListUnmuteDone => 'Muet désactivé';

  @override
  String get chatListHideDone => 'Masqué';

  @override
  String get chatListLeaveDone => 'Canal quitté';

  @override
  String chatListLeaveFailed(String error) {
    return 'Échec pour quitter le canal : $error';
  }

  @override
  String chatListMuteFailed(String error) {
    return 'Échec de l\'opération : $error';
  }

  @override
  String get chatListMarkReadFailed => 'Échec du marquage comme lu';

  @override
  String get createChannelTitle => 'Nouveau canal';

  @override
  String get createChannelNameLabel => 'Nom du canal';

  @override
  String get channelPublicLabel => 'Canal public';

  @override
  String get createChannelPublicAdminOnly => 'Seuls les administrateurs peuvent créer des canaux publics';

  @override
  String get createChannelSubmit => 'Créer';

  @override
  String get createChannelNameRequired => 'Veuillez saisir un nom de canal';

  @override
  String get createChannelFailed => 'Échec de la création du canal';

  @override
  String get channelSettingsTitle => 'Paramètres du canal';

  @override
  String get channelUpdated => 'Canal mis à jour';

  @override
  String get avatarUpdated => 'Avatar mis à jour';

  @override
  String get channelVisibilityChanged => 'Visibilité modifiée';

  @override
  String get inviteLinkCopied => 'Lien copié';

  @override
  String get channelOverview => 'Aperçu';

  @override
  String get channelNameLabel => 'Nom';

  @override
  String get channelDescriptionLabel => 'Description';

  @override
  String get channelSaveChanges => 'Enregistrer les modifications';

  @override
  String get channelAddMember => 'Ajouter un membre';

  @override
  String get channelInviteLinkSection => 'Lien d\'invitation';

  @override
  String get channelGenerateInviteLink => 'Générer un lien d\'invitation';

  @override
  String get channelMuteLabel => 'Rendre le canal muet';

  @override
  String get channelLeaveConfirmBody => 'Voulez-vous vraiment quitter ce canal ?';

  @override
  String get channelDeleteTitle => 'Supprimer le canal';

  @override
  String get channelDeleteConfirmBody => 'Cela supprimera définitivement le canal pour tous les membres. Cette action est irréversible.';

  @override
  String get actionLeave => 'Quitter';

  @override
  String get accountEditNameTitle => 'Modifier le nom';

  @override
  String get accountNameLabel => 'Nom';

  @override
  String get accountNameUpdated => 'Nom mis à jour';

  @override
  String get accountChangePasswordTitle => 'Changer le mot de passe';

  @override
  String get accountCurrentPasswordLabel => 'Mot de passe actuel';

  @override
  String get accountNewPasswordLabel => 'Nouveau mot de passe';

  @override
  String get accountPasswordChanged => 'Mot de passe modifié';

  @override
  String get chatActionCopy => 'Copier';

  @override
  String get chatActionForward => 'Transférer';

  @override
  String get chatActionSelect => 'Sélectionner';

  @override
  String get chatCopiedToClipboard => 'Copié dans le presse-papiers';

  @override
  String get chatForwardedMessagePreview => '[Message transféré]';

  @override
  String get chatAutoDelete1Month => '1 mois (30 jours)';

  @override
  String get chatAutoDeleteWholeChannel => 'Tout le canal';

  @override
  String get chatAutoDeleteChannelDescription => 'Supprimer les nouveaux messages de tous après le délai choisi.';

  @override
  String get chatAutoDeletePersonalDescription => 'Supprimer uniquement mes messages après le délai choisi.';

  @override
  String get chatAutoDeletePolicyDescription => 'La limite du canal s’applique à tous. Le réglage personnel peut supprimer vos messages plus tôt. Les messages existants conservent leur échéance.';

  @override
  String get chatAutoDeleteUnsupported => 'Le serveur ne prend pas en charge cette option. Mettez le serveur à jour.';

  @override
  String get chatAutoDeleteCheckingSupport => 'Vérification de la compatibilité du serveur…';

  @override
  String get chatAutoDeleteTitle => 'Suppression automatique des messages';

  @override
  String chatExpiresTooltip(String duration) {
    return 'Disparaît $duration après l\'envoi';
  }

  @override
  String get chatAutoDeleteOff => 'Désactivé';

  @override
  String get chatAutoDelete5Min => '5 minutes';

  @override
  String get chatAutoDelete10Min => '10 minutes';

  @override
  String get chatAutoDelete1Hour => '1 heure';

  @override
  String get chatAutoDelete1Day => '1 jour';

  @override
  String get chatAutoDelete1Week => '1 semaine';

  @override
  String get chatAutoDeleteSaved => 'Enregistré';

  @override
  String get chatAutoDeleteSaveFailed => 'Enregistrement échoué';

  @override
  String get forwardSheetTitle => 'Transférer à...';

  @override
  String get forwardMessageSent => 'Message transféré';

  @override
  String forwardFailed(String error) {
    return 'Transfert échoué : $error';
  }

  @override
  String get forwardNoConversations => 'Aucune conversation';

  @override
  String forwardSelectedCount(int count) {
    return '$count sélectionné(s)';
  }

  @override
  String get archiveForwardedLabel => 'Message(s) transféré(s)';

  @override
  String get archiveLoadFailed => 'Échec du chargement du message transféré';

  @override
  String get archiveTapToView => 'Appuyez pour voir les détails';

  @override
  String archiveViewAll(int count) {
    return 'Voir les $count messages';
  }

  @override
  String get voiceStartCall => 'Start voice call';

  @override
  String get voiceIncomingCall => 'Incoming call';

  @override
  String get voiceCallingOut => 'Calling...';

  @override
  String get voiceMute => 'Mute';

  @override
  String get voiceUnmute => 'Unmute';

  @override
  String get voiceDeafen => 'Deafen';

  @override
  String get voiceUndeafen => 'Undeafen';

  @override
  String get voiceCameraOn => 'Turn on camera';

  @override
  String get voiceCameraOff => 'Turn off camera';

  @override
  String get voiceSwitchCamera => 'Switch camera';

  @override
  String get voiceSelectCamera => 'Select camera';

  @override
  String get voiceNoCameras => 'No cameras available';

  @override
  String voiceCameraFallback(int index) {
    return 'Camera $index';
  }

  @override
  String get voiceShareScreen => 'Share screen';

  @override
  String get voiceFullscreen => 'Fullscreen';

  @override
  String get voiceLeave => 'Leave call';

  @override
  String get voiceConnected => 'Voice connected';

  @override
  String get voiceReconnecting => 'Reconnecting...';

  @override
  String get avoDescription => 'Generate your Avo from a name: the same name always creates the same avatar. Customize its style, color and energy, then save it for when your camera is off.';

  @override
  String get avoNameLabel => 'Name';

  @override
  String get avoStyleLabel => 'Style';

  @override
  String get avoStyleBlob => 'Blob';

  @override
  String get avoStyleRing => 'Ring';

  @override
  String get avoStyleWave => 'Wave';

  @override
  String avoEnergy(int percent) {
    return 'Energy $percent%';
  }

  @override
  String get avoSave => 'Save';

  @override
  String get avoSaved => 'Avo saved';

  @override
  String get avoServerUnsupported => 'The server does not support saving Avo avatars.';

  @override
  String avoServerVersionUnsupported(String version) {
    return 'The current server (version $version) does not support saving Avo avatars.';
  }

  @override
  String avoSaveFailed(String error) {
    return 'Unable to save Avo: $error';
  }

  @override
  String get avoPreviewHint => 'Move over a creature, rub across its body, or click it.';

  @override
  String get avoPreviewNameLabel => 'Name (default Han)';

  @override
  String avoVoiceLevel(int percent) {
    return 'Voice level $percent%';
  }

  @override
  String get avoNextVariant => 'Next variant';

  @override
  String appUpdateTitle(String version) {
    return 'Update available: $version';
  }

  @override
  String get appUpdateRequired => 'Please install this required update to continue using VoceChat.';

  @override
  String get appUpdateAvailable => 'A new version of VoceChat is available.';

  @override
  String get appUpdateOpenFailed => 'Could not open the download link. Please try again.';

  @override
  String get appUpdateLater => 'Later';

  @override
  String get appUpdateDownload => 'Download update';

  @override
  String get appUpdateSkipVersion => 'Skip this version';

  @override
  String appUpdateEmergencySkip(int remaining) {
    return 'Skip for 1 day ($remaining left)';
  }

  @override
  String get appUpdateEmergencyHint => 'You can postpone a required update 3 times for emergencies. Each skip hides the reminder for 24 hours, including after restarting the app.';

  @override
  String get appUpdateSkipFailed => 'Could not save update preferences. Skipping is unavailable; please try again or download the update.';

  @override
  String appUpdateDownloading(int percent) {
    return 'Downloading… $percent%';
  }

  @override
  String appUpdateDownloadingUnknown(String megabytes) {
    return 'Downloading… $megabytes MB';
  }

  @override
  String get appUpdateCancelDownload => 'Cancel download';

  @override
  String get appUpdateInstall => 'Install update';

  @override
  String get appUpdateAllowInstall => 'Allow installation';

  @override
  String get appUpdateInstallPermission => 'Allow VoceChat to install apps in Android settings, then return to continue installation.';

  @override
  String get appUpdateInvalidApk => 'The downloaded file is not a valid update for this app. Check the APK download link and build number, then download again.';

  @override
  String get appUpdateInstallerOpened => 'Confirm installation in the Android installer. If you cancelled, tap Install update to try again.';

  @override
  String get appUpdateDownloadFailed => 'Download failed. Check your network and available storage, then try again.';

  @override
  String get appUpdateInstallFailed => 'Could not open the installer. Please try again.';

  @override
  String get authSavedSessionMissing => 'Your saved sign-in information could not be found. Please sign in again.';

  @override
  String get authSavedSessionRejected => 'The server no longer accepts your saved session. Please sign in again.';

  @override
  String get authServerChanged => 'This address now belongs to a different server. Please sign in again.';

  @override
  String get authRememberedReadFailed => 'Your saved password could not be read. You can retry or enter it manually.';

  @override
  String get authRetrySavedPassword => 'Retry saved password';

  @override
  String get authSaveFailed => 'Could not save your sign-in information on this device. Please try again.';

  @override
  String get backgroundTitle => 'Keep running in background';

  @override
  String get backgroundDescription => 'Keep a foreground notification and receive messages over the current account’s connection. Off by default.';

  @override
  String get backgroundActionFailed => 'Unable to update background settings. Please try again.';

  @override
  String get backgroundSetupRequired => 'Allow notifications and tap “Disable battery optimization” to review the setting before enabling.';

  @override
  String get backgroundRunning => 'Background service is running';

  @override
  String get backgroundNotRunning => 'Enabled, but service is not running. Return to the app to retry.';

  @override
  String get backgroundDisabled => 'Background service is off';

  @override
  String get backgroundNotificationPermission => 'Allow message and foreground notifications';

  @override
  String get backgroundGranted => 'Allowed';

  @override
  String get backgroundBattery => 'Disable battery optimization';

  @override
  String get backgroundBatteryDescription => 'Allow unrestricted battery use so the message connection can continue while the screen is off.';

  @override
  String get backgroundManufacturer => 'Autostart and background restrictions';

  @override
  String get backgroundManufacturerDescription => 'In your phone’s app or battery settings, allow background activity and autostart. If available, lock VoceChat in recent apps. Options vary by manufacturer.';

  @override
  String get backgroundLimitations => 'Uses more battery. Calls remain active; idle background work is reduced. Only the current account receives messages. Force stop, reboot, or manufacturer cleanup can interrupt the service; reopen the app to restore it. Battery and notification permissions stay unchanged when this switch is turned off.';

  @override
  String get backgroundBatteryVisited => 'Settings reviewed; background mode can be enabled. Some phones cannot report this accurately. Please confirm unrestricted battery use in system settings.';

  @override
  String get contactsFindUser => 'Find a user';

  @override
  String get contactsSearchByName => 'Search by name';

  @override
  String get contactsSearchByEmail => 'Search by email';

  @override
  String get contactsSearchById => 'Search by user ID';

  @override
  String get contactsSearchRequired => 'Enter a search term';

  @override
  String get contactsSearchInvalidId => 'Enter a valid user ID';

  @override
  String get contactsUserNotFound => 'User not found';

  @override
  String get contactsSearchDisabled => 'This server has disabled user search.';

  @override
  String get contactsSearchFailed => 'Could not search for users. Try again.';

  @override
  String get contactsInvite => 'Invite to server';

  @override
  String get contactsInviteFailed => 'Could not create an invitation link.';

  @override
  String get contactsRemove => 'Remove contact';

  @override
  String get contactsRemoveConfirm => 'Remove this user from your contacts?';

  @override
  String get contactsBlock => 'Block';

  @override
  String get contactsBlockConfirm => 'Block direct messages from this user?';

  @override
  String get contactsUnblock => 'Unblock';

  @override
  String get contactsEditRemark => 'Edit contact note';

  @override
  String get contactsCopyEmail => 'Copy email address';

  @override
  String get contactsEmailCopied => 'Email address copied';

  @override
  String get contactsAddDisabled => 'This server has disabled adding contacts.';

  @override
  String get contactsUpdateFailed => 'Could not update this contact. Try again.';

  @override
  String get contactsUpdated => 'Contact updated';

  @override
  String get voiceStartFailed => 'Could not start the call.';

  @override
  String get authSendEmailLink => 'Send email link';

  @override
  String get authEmailLinkSent => 'Check your email and paste the link below.';

  @override
  String get authEmailLinkSendFailed => 'Could not request the email link. Try again.';

  @override
  String get authPasteEmailLink => 'Paste the link from your email';

  @override
  String get authEmailLinkInvalid => 'Enter the full email link for this server and action.';

  @override
  String get authEmailLinkRejected => 'The email link may be invalid, expired, or already used.';

  @override
  String get authConfirmEmailLink => 'Confirm registration by email';

  @override
  String get authRegisterWithEmailLink => 'Register with an email link';

  @override
  String get authRegistrationLinkSent => 'Check your email, then paste the confirmation link to finish signing up.';

  @override
  String get authPasskeyInBrowser => 'Use a passkey in your browser';

  @override
  String get authSignInInBrowser => 'Sign in in your browser';

  @override
  String get authGuestInBrowser => 'Browse as a guest';

  @override
  String get storageMediaPreviews => 'Automatically load chat media previews';

  @override
  String get storageWifiOrEthernet => 'Wi-Fi or Ethernet';

  @override
  String get storageAnyConnection => 'Any network';

  @override
  String get storageManualMedia => 'Tap to load';

  @override
  String get storageLoadMediaPreview => 'Load preview';

  @override
  String get storageMediaPreferenceFailed => 'Could not save the media preview preference.';

  @override
  String get notificationsEmail => 'Email notifications';

  @override
  String get notificationsEmailSubtitle => 'Receive message notifications by email.';

  @override
  String get notificationsManagedByDevice => 'Manage push notifications in your device settings.';

  @override
  String get notificationsEmailUnavailable => 'Email notifications are unavailable on this server.';

  @override
  String get notificationsSaveFailed => 'Could not save notification settings.';

  @override
  String get serverFilesTitle => 'Server files';

  @override
  String get serverFilesSubtitle => 'Browse uploaded files';

  @override
  String get serverFilesType => 'File type';

  @override
  String get serverFilesDate => 'Uploaded';

  @override
  String get serverFilesChannel => 'Channel';

  @override
  String get serverFilesDocuments => 'Documents';

  @override
  String get serverFilesImages => 'Images';

  @override
  String get serverFilesAudio => 'Audio';

  @override
  String get serverFilesVideo => 'Video';

  @override
  String get serverFilesAll => 'All';

  @override
  String get serverFilesPrevious => 'Previous page';

  @override
  String get serverFilesNext => 'Next page';

  @override
  String serverFilesPage(int page) {
    return 'Page $page';
  }

  @override
  String serverFilesLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last $days days',
      one: 'Last day',
    );
    return '$_temp0';
  }

  @override
  String get serverFilesForbidden => 'Only server administrators can view these files.';

  @override
  String get serverFilesUnavailable => 'This server does not provide file browsing.';

  @override
  String get serverFilesLoadFailed => 'Could not load server files.';

  @override
  String get serverFilesEmpty => 'No files on this page.';

  @override
  String get passkeysTitle => 'Passkeys';

  @override
  String get passkeysAdd => 'Add passkey';

  @override
  String get passkeysEmpty => 'No passkeys for this account.';

  @override
  String get passkeysName => 'Passkey name';

  @override
  String get passkeysRemove => 'Remove passkey';

  @override
  String get passkeysRemoveConfirm => 'This passkey will no longer sign in to this account.';

  @override
  String get passkeysNoneForLogin => 'No passkey found for this login.';

  @override
  String get passkeysSetupUnavailable => 'This app platform cannot create passkeys for this server.';

  @override
  String get passkeysPlatformFailed => 'Passkey operation failed. Check the server’s app association and try again.';

  @override
  String get authGoogleSignIn => 'Sign in with Google';

  @override
  String get authGoogleFailed => 'Google sign-in failed. Check the server and app’s Google configuration.';

  @override
  String get authGithubSignIn => 'Sign in with GitHub';

  @override
  String get authGithubFailed => 'GitHub sign-in could not finish. Close this page and try again.';
}
