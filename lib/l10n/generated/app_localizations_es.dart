import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppL10nEs extends AppL10n {
  AppL10nEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'VoceChat';

  @override
  String get appLoadingSlowTitle => 'La carga está tardando más de lo habitual';

  @override
  String get appLoadingSlowBody => 'Seguimos intentando cargar la aplicación. Puedes seguir esperando o volver a intentarlo. Tus cuentas guardadas no se eliminarán.';

  @override
  String get appRecoveryTitle => 'No se puede mostrar esta página';

  @override
  String get appRecoveryBody => 'Se produjo un error al cargar la interfaz. Vuelve a intentarlo. Tus cuentas guardadas no se eliminarán.';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionOpen => 'Abrir';

  @override
  String get actionChange => 'Cambiar';

  @override
  String get actionContact => 'Contacto';

  @override
  String get actionEdit => 'Editar';

  @override
  String get actionSend => 'Enviar';

  @override
  String get actionSearch => 'Buscar';

  @override
  String get actionMore => 'Más';

  @override
  String get actionRetry => 'Reintentar';

  @override
  String get chatToolPin => 'Fijado';

  @override
  String get chatActionReact => 'Añadir reacción';

  @override
  String get chatActionReply => 'Responder';

  @override
  String get chatActionEdit => 'Editar';

  @override
  String get chatActionDelete => 'Eliminar';

  @override
  String get chatEditMarker => '(editado)';

  @override
  String chatReplyingTo(String name) {
    return 'Respondiendo a $name';
  }

  @override
  String get chatDeleteConfirmTitle => '¿Eliminar mensaje?';

  @override
  String get chatDeleteConfirmBody => 'Esta acción no se puede deshacer.';

  @override
  String get chatEditCancel => 'Cancelar';

  @override
  String get chatEditSave => 'Guardar';

  @override
  String get chatFileDetailsTitle => 'Detalles del archivo';

  @override
  String get chatFileNameLabel => 'Nombre';

  @override
  String chatEditFailed(String error) {
    return 'Error al editar: $error';
  }

  @override
  String chatDeleteFailed(String error) {
    return 'Error al eliminar: $error';
  }

  @override
  String chatReplyFailed(String error) {
    return 'Error al responder: $error';
  }

  @override
  String get chatReplyDeleted => 'Este mensaje ha sido eliminado.';

  @override
  String get chatReplyVoiceMessage => '[Mensaje de voz]';

  @override
  String get chatToolSaved => 'Guardado';

  @override
  String get chatToolMembers => 'Miembros';

  @override
  String get chatToolEmpty => 'Todavía no hay contenido.';

  @override
  String get chatToolPinEmpty => 'No hay mensajes fijados.';

  @override
  String get chatToolSavedEmpty => 'No hay mensajes guardados.';

  @override
  String get chatToolMembersEmpty => 'No hay miembros.';

  @override
  String get chatToolUnpin => 'Desfijar';

  @override
  String get chatToolRemoveFav => 'Quitar';

  @override
  String get chatToolPinFail => 'Error al fijar';

  @override
  String get chatToolUnpinFail => 'Error al desfijar';

  @override
  String get chatToolSaveFail => 'Error al guardar';

  @override
  String get chatToolRemoveFavFail => 'Error al quitar';

  @override
  String get chatToolSavedAdded => 'Guardado';

  @override
  String get chatToolPinAdded => 'Fijado';

  @override
  String get chatToolUnpinned => 'Desfijado';

  @override
  String get chatSearchHint => 'Buscar mensajes';

  @override
  String get chatSearchEmpty => 'No hay mensajes coincidentes.';

  @override
  String get navChats => 'Chats';

  @override
  String get navContacts => 'Contactos';

  @override
  String get navSettings => 'Configuración';

  @override
  String get navSaved => 'Guardados';

  @override
  String get comingSoon => 'Próximamente';

  @override
  String get actionBack => 'Atrás';

  @override
  String get actionClose => 'Cerrar';

  @override
  String get memberRoleOwner => 'Propietario';

  @override
  String get tooltipDownload => 'Descargar';

  @override
  String get downloadSaved => 'Saved';

  @override
  String get downloadFailed => 'Download failed';

  @override
  String get tooltipZoomIn => 'Acercar';

  @override
  String get tooltipZoomOut => 'Alejar';

  @override
  String get tooltipFullscreen => 'Pantalla completa';

  @override
  String get tooltipExitFullscreen => 'Salir de pantalla completa';

  @override
  String get tooltipShowPassword => 'Mostrar contraseña';

  @override
  String get tooltipHidePassword => 'Ocultar contraseña';

  @override
  String get reactionDeletedUser => 'Usuario eliminado';

  @override
  String reactionTooltipMany(String names, int count, String emoji) {
    return '$names y $count más reaccionaron con $emoji';
  }

  @override
  String reactionTooltipFew(String names, String emoji) {
    return '$names reaccionaron con $emoji';
  }

  @override
  String get expiredImageTitle => 'Imagen no encontrada';

  @override
  String get expiredImageBody => 'La imagen expiró o fue eliminada';

  @override
  String get expiredVideoTitle => 'Video no encontrado';

  @override
  String get expiredVideoBody => 'El video expiró o fue eliminado';

  @override
  String get expiredAudioTitle => 'Audio no encontrado';

  @override
  String get expiredAudioBody => 'El audio expiró o fue eliminado';

  @override
  String get expiredFileTitle => 'Archivo no encontrado';

  @override
  String get expiredFileBody => 'El archivo expiró o fue eliminado';

  @override
  String get mediaLoadFailedRetry => 'Failed to load — tap to retry';

  @override
  String get mediaLikelyIncompatible => 'This device can\'t play this video format. Try downloading it instead.';

  @override
  String get featureUnavailable => 'Esta función no está disponible todavía';

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get settingsGroupGeneral => 'general';

  @override
  String get settingsGroupAbout => 'acerca de';

  @override
  String get settingsMyAccount => 'Mi cuenta';

  @override
  String get settingsNotifications => 'Notificaciones';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsStorage => 'Almacenamiento y datos';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get settingsLogout => 'Cerrar sesión';

  @override
  String get settingsLogoutConfirmTitle => '¿Cerrar sesión?';

  @override
  String get settingsLogoutConfirmContent => 'Deberás iniciar sesión de nuevo para acceder a este servidor.';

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
  String get accountEmail => 'Correo electrónico';

  @override
  String get accountUsername => 'Nombre de usuario';

  @override
  String get accountPassword => 'Contraseña';

  @override
  String get accountPasswordMasked => '*********';

  @override
  String get notificationsPush => 'Notificaciones push';

  @override
  String get notificationsPushSubtitle => 'Recibe avisos de nuevos mensajes y menciones.';

  @override
  String get notificationsSound => 'Sonidos de notificación';

  @override
  String get notificationsSoundSubtitle => 'Reproduce un sonido al recibir mensajes.';

  @override
  String get notificationsMentionsOnly => 'Solo menciones';

  @override
  String get notificationsMentionsOnlySubtitle => 'Notificar solo para @menciones.';

  @override
  String get appearanceTheme => 'TEMA';

  @override
  String get appearanceLight => 'Claro';

  @override
  String get appearanceSystem => 'Predeterminado del sistema';

  @override
  String get appearanceDark => 'Oscuro';

  @override
  String get appearanceFontSize => 'Tamaño del texto';

  @override
  String get appearanceFontSizeDescription => 'Desliza para ajustar el tamaño del texto en toda la app. Los cambios se guardan automáticamente.';

  @override
  String get appearanceFontSizePreview => 'Elige un tamaño cómodo para leer y conversar.';

  @override
  String appearanceFontSizeDefault(int percent) {
    return '$percent% (Predeterminado)';
  }

  @override
  String appearanceFontSizeValue(int percent) {
    return '$percent%';
  }

  @override
  String get appearanceFontSizeReset => 'Restablecer';

  @override
  String get appearanceFontSizeSaveFailed => 'No se pudo guardar el tamaño del texto. Inténtalo de nuevo.';

  @override
  String get appearanceLanguage => 'IDIOMA';

  @override
  String get languageSystem => 'Predeterminado del sistema';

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
  String get storageUsage => 'Uso de almacenamiento';

  @override
  String get storageAutoDownload => 'Descargar multimedia automáticamente';

  @override
  String get storageWifiOnly => 'Solo Wi-Fi';

  @override
  String get storageClearCache => 'Borrar caché';

  @override
  String get storageClearCacheConfirmTitle => '¿Borrar caché?';

  @override
  String get storageClearCacheConfirmBody => 'Esto elimina los mensajes e imágenes almacenados localmente. Se volverán a descargar cuando sea necesario.';

  @override
  String get storageClearCacheConfirm => 'Borrar';

  @override
  String get storageCacheCleared => 'Caché borrada';

  @override
  String get aboutAppVersion => 'Versión de la app';

  @override
  String get aboutServerVersion => 'Versión del servidor';

  @override
  String get aboutWebsite => 'Sitio web';

  @override
  String get aboutReportBug => 'Reportar un error';

  @override
  String get aboutReportBugSubtitle => 'Ayúdanos a mejorar VoceChat.';

  @override
  String get loginWelcomeBack => 'Bienvenido de nuevo';

  @override
  String get loginEmail => 'Correo electrónico';

  @override
  String get loginEmailRequired => 'El correo electrónico es obligatorio';

  @override
  String get loginEmailInvalid => 'Introduce una dirección de correo válida';

  @override
  String get loginPassword => 'Contraseña';

  @override
  String get loginPasswordRequired => 'La contraseña es obligatoria';

  @override
  String get loginPasswordTooShort => 'La contraseña debe tener al menos 6 caracteres';

  @override
  String get loginForgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get loginRememberMe => 'Recordar contraseña';

  @override
  String get loginSignIn => 'Iniciar sesión';

  @override
  String get loginMagicLink => 'Usar enlace mágico';

  @override
  String get loginPasskey => 'Iniciar sesión con clave de acceso';

  @override
  String get loginSwitchServer => 'Cambiar de servidor';

  @override
  String get loginNoAccount => '¿No tienes una cuenta? ';

  @override
  String get loginSignUp => 'Registrarse';

  @override
  String get loginErrorInvalidCredentials => 'Correo electrónico o contraseña incorrectos';

  @override
  String get loginErrorAccountFrozen => 'Esta cuenta ha sido congelada. Contacta con tu administrador.';

  @override
  String get loginErrorNotInvited => 'No se encontró ninguna cuenta asociada. Pide a un administrador un enlace de invitación.';

  @override
  String get loginErrorMethodNotSupported => 'El servidor no admite este método de inicio de sesión.';

  @override
  String get loginErrorCannotReachServer => 'No se puede contactar con el servidor. Comprueba tu red o la URL del servidor.';

  @override
  String get registerTitle => 'Crear cuenta';

  @override
  String get registerHeader => 'Únete a la conversación';

  @override
  String get registerSubtitle => 'Completa tus datos para empezar.';

  @override
  String get registerName => 'Nombre completo';

  @override
  String get registerNameRequired => 'El nombre es obligatorio';

  @override
  String get registerNameTooShort => 'El nombre debe tener al menos 2 caracteres';

  @override
  String get registerEmailRequired => 'El correo electrónico es obligatorio';

  @override
  String get registerEmailInvalid => 'Introduce un correo electrónico válido';

  @override
  String get registerPasswordRequired => 'La contraseña es obligatoria';

  @override
  String get registerPasswordTooShort => 'Se requieren al menos 6 caracteres';

  @override
  String get registerConfirmPassword => 'Confirmar contraseña';

  @override
  String get registerConfirmRequired => 'Confirma tu contraseña';

  @override
  String get registerConfirmMismatch => 'Las contraseñas no coinciden';

  @override
  String get registerCreate => 'Crear cuenta';

  @override
  String get registerMagicLink => 'Enviar enlace de invitación en su lugar';

  @override
  String get registerEmailFirst => 'Introduce primero tu correo electrónico';

  @override
  String get registerInvitationSent => 'Enlace de invitación enviado';

  @override
  String get registerHaveAccount => '¿Ya tienes una cuenta? ';

  @override
  String get registerInviteRequiresEmailConfirmation => 'This server requires email confirmation for invited signups, which isn\'t supported yet. Please ask your admin for help.';

  @override
  String get serverPickerTitle => 'Seleccionar servidor';

  @override
  String get serverPickerEmptyTitle => 'Conéctate a un servidor VoceChat';

  @override
  String get serverPickerEmptySubtitle => 'Agrega un servidor para empezar a chatear con tu equipo.';

  @override
  String get serverPickerAddFirst => 'Agrega tu primer servidor';

  @override
  String get serverPickerAdd => 'Agregar servidor';

  @override
  String get serverPickerContinue => 'Continuar';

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
  String get serverAddTitle => 'Agregar servidor';

  @override
  String get serverUrl => 'URL del servidor';

  @override
  String get serverUrlHint => 'https://chat.example.com';

  @override
  String get serverUrlRequired => 'La URL es obligatoria';

  @override
  String get serverUrlMustHttps => 'Debe empezar con http:// o https://';

  @override
  String get serverTesting => 'Probando…';

  @override
  String get serverTestConnection => 'Probar conexión';

  @override
  String get serverTestSuccess => 'Conexión exitosa';

  @override
  String get serverTestFailed => 'No se pudo conectar con el servidor';

  @override
  String get serverSave => 'Guardar y continuar';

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
  String get chatListSearch => 'Buscar...';

  @override
  String get chatListNewChat => 'Nuevo chat';

  @override
  String get chatListLoading => 'Cargando chats…';

  @override
  String get chatListUpdating => 'Actualizando…';

  @override
  String get chatListEmpty => 'Todavía no hay conversaciones';

  @override
  String chatListNoResults(String query) {
    return 'No hay resultados para \"$query\"';
  }

  @override
  String get chatListSelectTitle => 'Selecciona una conversación';

  @override
  String get chatListSelectSubtitle => 'Elige un chat del panel izquierdo para empezar a escribir';

  @override
  String get chatListPin => 'Fijar arriba';

  @override
  String get chatListUnpin => 'Desfijar';

  @override
  String chatListPinFailed(String error) {
    return 'Error al fijar: $error';
  }

  @override
  String chatListUnpinFailed(String error) {
    return 'Error al desfijar: $error';
  }

  @override
  String get timeJustNow => 'justo ahora';

  @override
  String timeMinutesAgo(int count) {
    return 'hace $count min';
  }

  @override
  String timeHoursAgo(int count) {
    return 'hace $count horas';
  }

  @override
  String timeDaysAgo(int count) {
    return 'hace $count días';
  }

  @override
  String get contactsSearch => 'Buscar...';

  @override
  String get contactsAdd => 'Agregar contacto';

  @override
  String get contactsLoading => 'Cargando contactos…';

  @override
  String get contactsEmpty => 'No se encontraron contactos';

  @override
  String contactsSectionBot(int count) {
    return 'BOT - $count';
  }

  @override
  String contactsSectionContact(int count) {
    return 'CONTACTO - $count';
  }

  @override
  String get contactsSelectTitle => 'Selecciona un contacto';

  @override
  String get contactsSelectSubtitle => 'Elige a alguien de la lista para ver su perfil';

  @override
  String get contactsMessage => 'Mensaje';

  @override
  String get contactsCall => 'Llamar';

  @override
  String get chatLoadingMessages => 'Cargando mensajes…';

  @override
  String get chatStatusOnline => 'En línea';

  @override
  String get chatStatusOffline => 'Desconectado';

  @override
  String get chatGroupIntro => '¡Preséntate a la comunidad!';

  @override
  String get chatEmpty => 'Todavía no hay mensajes';

  @override
  String chatSendFailed(String error) {
    return 'Error al enviar: $error';
  }

  @override
  String chatMessagePlaceholderChannel(String name) {
    return 'Mensaje a #$name';
  }

  @override
  String chatMessagePlaceholderUser(String name) {
    return 'Mensaje a $name';
  }

  @override
  String get chatPinned => 'fijado';

  @override
  String get chatUnsupported => '[mensaje no compatible]';

  @override
  String get chatOpenLinkFailed => 'No se pudo abrir el enlace. Inténtalo de nuevo o cópialo en tu navegador.';

  @override
  String get chatMarkdown => 'Markdown';

  @override
  String get chatAttach => 'Adjuntar';

  @override
  String get chatVoiceMessage => 'Mensaje de voz';

  @override
  String get chatVideoMessage => 'Mensaje de video';

  @override
  String get chatVoiceRecording => 'Grabando mensaje de voz';

  @override
  String get chatVoiceRecordingCancel => 'Cancelar';

  @override
  String get chatVoiceRecordingSend => 'Enviar';

  @override
  String get chatRecordingPermissionDenied => 'Permiso denegado: habilita el acceso al micrófono o la cámara en la configuración del sistema';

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
    return 'Enviar a $name';
  }

  @override
  String get chatDropOverlayHint => 'Suelta los archivos aquí para enviarlos';

  @override
  String get chatMessageUnavailable => 'Este mensaje ya no está disponible o no se pudo cargar.';

  @override
  String get chatEmoji => 'Emoji';

  @override
  String chatUserFallback(int uid) {
    return 'Usuario $uid';
  }

  @override
  String chatGroupFallback(int gid) {
    return 'Grupo $gid';
  }

  @override
  String get previewFile => '[Archivo]';

  @override
  String get previewVoice => '[Voz]';

  @override
  String get previewArchive => '[Archivo comprimido]';

  @override
  String get previewImage => '[Imagen]';

  @override
  String get previewReaction => '[Reacción]';

  @override
  String errorPrefix(String message) {
    return 'Error: $message';
  }

  @override
  String get errorRequestFailed => 'Error en la solicitud';

  @override
  String get authKickedFromOtherDevice => 'Sesión cerrada: tu cuenta acaba de iniciar sesión en otro dispositivo.';

  @override
  String get authAccountDeleted => 'Tu cuenta ha sido eliminada.';

  @override
  String get authPasswordChanged => 'Tu contraseña ha cambiado. Inicia sesión de nuevo.';

  @override
  String get authSessionEnded => 'Tu sesión ha finalizado. Inicia sesión de nuevo.';

  @override
  String get chatListMarkRead => 'Marcar como leído';

  @override
  String get chatListMute => 'Silenciar';

  @override
  String get chatListUnmute => 'Quitar silencio';

  @override
  String get chatListHide => 'Ocultar';

  @override
  String get chatListLeave => 'Abandonar canal';

  @override
  String get chatListMarkReadDone => 'Marcado como leído';

  @override
  String get chatListMuteDone => 'Silenciado';

  @override
  String get chatListUnmuteDone => 'Silencio desactivado';

  @override
  String get chatListHideDone => 'Oculto';

  @override
  String get chatListLeaveDone => 'Canal abandonado';

  @override
  String chatListLeaveFailed(String error) {
    return 'Error al abandonar: $error';
  }

  @override
  String chatListMuteFailed(String error) {
    return 'Error al silenciar: $error';
  }

  @override
  String get chatListMarkReadFailed => 'Error al marcar como leído';

  @override
  String get createChannelTitle => 'Nuevo canal';

  @override
  String get createChannelNameLabel => 'Nombre del canal';

  @override
  String get channelPublicLabel => 'Canal público';

  @override
  String get createChannelPublicAdminOnly => 'Solo los administradores pueden crear canales públicos';

  @override
  String get createChannelSubmit => 'Crear';

  @override
  String get createChannelNameRequired => 'Introduce un nombre para el canal';

  @override
  String get createChannelFailed => 'Error al crear el canal';

  @override
  String get channelSettingsTitle => 'Configuración del canal';

  @override
  String get channelUpdated => 'Canal actualizado';

  @override
  String get avatarUpdated => 'Avatar actualizado';

  @override
  String get channelVisibilityChanged => 'Visibilidad cambiada';

  @override
  String get inviteLinkCopied => 'Enlace copiado';

  @override
  String get channelOverview => 'Resumen';

  @override
  String get channelNameLabel => 'Nombre';

  @override
  String get channelDescriptionLabel => 'Descripción';

  @override
  String get channelSaveChanges => 'Guardar cambios';

  @override
  String get channelAddMember => 'Agregar miembro';

  @override
  String get channelInviteLinkSection => 'Enlace de invitación';

  @override
  String get channelGenerateInviteLink => 'Generar enlace de invitación';

  @override
  String get channelMuteLabel => 'Silenciar canal';

  @override
  String get channelLeaveConfirmBody => '¿Seguro que quieres abandonar este canal?';

  @override
  String get channelDeleteTitle => 'Eliminar canal';

  @override
  String get channelDeleteConfirmBody => 'Esto eliminará permanentemente el canal para todos los miembros. Esta acción no se puede deshacer.';

  @override
  String get actionLeave => 'Abandonar';

  @override
  String get accountEditNameTitle => 'Editar nombre';

  @override
  String get accountNameLabel => 'Nombre';

  @override
  String get accountNameUpdated => 'Nombre actualizado';

  @override
  String get accountChangePasswordTitle => 'Cambiar contraseña';

  @override
  String get accountCurrentPasswordLabel => 'Contraseña actual';

  @override
  String get accountNewPasswordLabel => 'Nueva contraseña';

  @override
  String get accountPasswordChanged => 'Contraseña cambiada';

  @override
  String get chatActionCopy => 'Copiar';

  @override
  String get chatActionForward => 'Reenviar';

  @override
  String get chatActionSelect => 'Seleccionar';

  @override
  String get chatCopiedToClipboard => 'Copiado al portapapeles';

  @override
  String get chatForwardedMessagePreview => '[Mensaje reenviado]';

  @override
  String get chatAutoDelete1Month => '1 mes (30 días)';

  @override
  String get chatAutoDeleteWholeChannel => 'Todo el canal';

  @override
  String get chatAutoDeleteChannelDescription => 'Eliminar automáticamente los mensajes nuevos de todos tras el tiempo seleccionado.';

  @override
  String get chatAutoDeletePersonalDescription => 'Eliminar solo mis mensajes tras el tiempo seleccionado.';

  @override
  String get chatAutoDeletePolicyDescription => 'El límite del canal se aplica a todos. La configuración personal puede eliminar tus mensajes antes. Los mensajes existentes conservan su vencimiento.';

  @override
  String get chatAutoDeleteUnsupported => 'El servidor no admite esta opción. Actualiza el servidor.';

  @override
  String get chatAutoDeleteCheckingSupport => 'Comprobando compatibilidad del servidor…';

  @override
  String get chatAutoDeleteTitle => 'Eliminación automática de mensajes';

  @override
  String chatExpiresTooltip(String duration) {
    return 'Desaparece $duration después de enviarse';
  }

  @override
  String get chatAutoDeleteOff => 'Desactivado';

  @override
  String get chatAutoDelete5Min => '5 minutos';

  @override
  String get chatAutoDelete10Min => '10 minutos';

  @override
  String get chatAutoDelete1Hour => '1 hora';

  @override
  String get chatAutoDelete1Day => '1 día';

  @override
  String get chatAutoDelete1Week => '1 semana';

  @override
  String get chatAutoDeleteSaved => 'Guardado';

  @override
  String get chatAutoDeleteSaveFailed => 'Error al guardar';

  @override
  String get forwardSheetTitle => 'Reenviar a...';

  @override
  String get forwardMessageSent => 'Mensaje reenviado';

  @override
  String forwardFailed(String error) {
    return 'Error al reenviar: $error';
  }

  @override
  String get forwardNoConversations => 'No hay conversaciones';

  @override
  String forwardSelectedCount(int count) {
    return '$count seleccionados';
  }

  @override
  String get archiveForwardedLabel => 'Mensaje(s) reenviado(s)';

  @override
  String get archiveLoadFailed => 'Error al cargar el mensaje reenviado';

  @override
  String get archiveTapToView => 'Toca para ver detalles';

  @override
  String archiveViewAll(int count) {
    return 'Ver los $count mensajes';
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
