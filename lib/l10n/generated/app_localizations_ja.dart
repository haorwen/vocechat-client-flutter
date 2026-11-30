import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppL10nJa extends AppL10n {
  AppL10nJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'VoceChat';

  @override
  String get appLoadingSlowTitle => '読み込みに時間がかかっています';

  @override
  String get appLoadingSlowBody => 'アプリの読み込みを続けています。このまま待つか、再試行してください。保存済みのアカウントは削除されません。';

  @override
  String get appRecoveryTitle => 'このページを表示できません';

  @override
  String get appRecoveryBody => '画面の読み込み中にエラーが発生しました。再試行してください。保存済みのアカウントは削除されません。';

  @override
  String get actionCancel => 'キャンセル';

  @override
  String get actionOpen => '開く';

  @override
  String get actionChange => '変更';

  @override
  String get actionContact => '連絡先';

  @override
  String get actionEdit => '編集';

  @override
  String get actionSend => '送信';

  @override
  String get actionSearch => '検索';

  @override
  String get actionMore => 'その他';

  @override
  String get actionRetry => '再試行';

  @override
  String get chatToolPin => 'ピン留め';

  @override
  String get chatActionReact => 'リアクションを追加';

  @override
  String get chatActionReply => '返信';

  @override
  String get chatActionEdit => '編集';

  @override
  String get chatActionDelete => '削除';

  @override
  String get chatEditMarker => '（編集済み）';

  @override
  String chatReplyingTo(String name) {
    return '$name に返信中';
  }

  @override
  String get chatDeleteConfirmTitle => 'メッセージを削除しますか？';

  @override
  String get chatDeleteConfirmBody => 'この操作は取り消せません。';

  @override
  String get chatEditCancel => 'キャンセル';

  @override
  String get chatEditSave => '保存';

  @override
  String get chatFileDetailsTitle => 'ファイル詳細';

  @override
  String get chatFileNameLabel => '名前';

  @override
  String chatEditFailed(String error) {
    return '編集に失敗しました：$error';
  }

  @override
  String chatDeleteFailed(String error) {
    return '削除に失敗しました：$error';
  }

  @override
  String chatReplyFailed(String error) {
    return '返信に失敗しました：$error';
  }

  @override
  String get chatReplyDeleted => 'このメッセージは削除されました。';

  @override
  String get chatReplyVoiceMessage => '[音声メッセージ]';

  @override
  String get chatToolSaved => 'お気に入り';

  @override
  String get chatToolMembers => 'メンバー';

  @override
  String get chatToolEmpty => 'まだ内容がありません。';

  @override
  String get chatToolPinEmpty => 'ピン留めされたメッセージはありません。';

  @override
  String get chatToolSavedEmpty => 'お気に入りのメッセージはありません。';

  @override
  String get chatToolMembersEmpty => 'メンバーがいません。';

  @override
  String get chatToolUnpin => 'ピン留め解除';

  @override
  String get chatToolRemoveFav => '削除';

  @override
  String get chatToolPinFail => 'ピン留めに失敗しました';

  @override
  String get chatToolUnpinFail => 'ピン留め解除に失敗しました';

  @override
  String get chatToolSaveFail => 'お気に入り登録に失敗しました';

  @override
  String get chatToolRemoveFavFail => '削除に失敗しました';

  @override
  String get chatToolSavedAdded => 'お気に入りに追加しました';

  @override
  String get chatToolPinAdded => 'ピン留めしました';

  @override
  String get chatToolUnpinned => 'ピン留めを解除しました';

  @override
  String get chatSearchHint => 'メッセージを検索';

  @override
  String get chatSearchEmpty => '一致するメッセージがありません。';

  @override
  String get navChats => 'チャット';

  @override
  String get navContacts => '連絡先';

  @override
  String get navSettings => '設定';

  @override
  String get navSaved => 'お気に入り';

  @override
  String get comingSoon => '近日公開';

  @override
  String get actionBack => '戻る';

  @override
  String get actionClose => '閉じる';

  @override
  String get memberRoleOwner => 'オーナー';

  @override
  String get tooltipDownload => 'ダウンロード';

  @override
  String get downloadSaved => 'Saved';

  @override
  String get downloadFailed => 'Download failed';

  @override
  String get tooltipZoomIn => '拡大';

  @override
  String get tooltipZoomOut => '縮小';

  @override
  String get tooltipFullscreen => '全画面表示';

  @override
  String get tooltipExitFullscreen => '全画面表示を終了';

  @override
  String get tooltipShowPassword => 'パスワードを表示';

  @override
  String get tooltipHidePassword => 'パスワードを隠す';

  @override
  String get reactionDeletedUser => '削除されたユーザー';

  @override
  String reactionTooltipMany(String names, int count, String emoji) {
    return '$names と他 $count 人が $emoji でリアクションしました';
  }

  @override
  String reactionTooltipFew(String names, String emoji) {
    return '$names が $emoji でリアクションしました';
  }

  @override
  String get expiredImageTitle => '画像が見つかりません';

  @override
  String get expiredImageBody => '画像の有効期限が切れたか削除されました';

  @override
  String get expiredVideoTitle => '動画が見つかりません';

  @override
  String get expiredVideoBody => '動画の有効期限が切れたか削除されました';

  @override
  String get expiredAudioTitle => '音声が見つかりません';

  @override
  String get expiredAudioBody => '音声の有効期限が切れたか削除されました';

  @override
  String get expiredFileTitle => 'ファイルが見つかりません';

  @override
  String get expiredFileBody => 'ファイルの有効期限が切れたか削除されました';

  @override
  String get mediaLoadFailedRetry => 'Failed to load — tap to retry';

  @override
  String get mediaLikelyIncompatible => 'This device can\'t play this video format. Try downloading it instead.';

  @override
  String get featureUnavailable => 'この機能はまだご利用いただけません';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsGroupGeneral => '一般';

  @override
  String get settingsGroupAbout => 'このアプリについて';

  @override
  String get settingsMyAccount => 'マイアカウント';

  @override
  String get settingsNotifications => '通知';

  @override
  String get settingsAppearance => '外観';

  @override
  String get settingsStorage => 'ストレージとデータ';

  @override
  String get settingsAbout => 'このアプリについて';

  @override
  String get settingsLogout => 'ログアウト';

  @override
  String get settingsLogoutConfirmTitle => 'ログアウトしますか？';

  @override
  String get settingsLogoutConfirmContent => 'このサーバーに再度アクセスするには、もう一度ログインする必要があります。';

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
  String get accountEmail => 'メールアドレス';

  @override
  String get accountUsername => 'ユーザー名';

  @override
  String get accountPassword => 'パスワード';

  @override
  String get accountPasswordMasked => '*********';

  @override
  String get notificationsPush => 'プッシュ通知';

  @override
  String get notificationsPushSubtitle => '新しいメッセージやメンションの通知を受け取ります。';

  @override
  String get notificationsSound => '通知音';

  @override
  String get notificationsSoundSubtitle => 'メッセージ受信時に着信音を鳴らします。';

  @override
  String get notificationsMentionsOnly => 'メンションのみ';

  @override
  String get notificationsMentionsOnlySubtitle => '@メンションのみ通知します。';

  @override
  String get appearanceTheme => 'テーマ';

  @override
  String get appearanceLight => 'ライト';

  @override
  String get appearanceSystem => 'システムに従う';

  @override
  String get appearanceDark => 'ダーク';

  @override
  String get appearanceFontSize => '文字サイズ';

  @override
  String get appearanceFontSizeDescription => 'スライダーでアプリ全体の文字サイズを調整できます。変更は自動的に保存されます。';

  @override
  String get appearanceFontSizePreview => '読みやすく、チャットしやすい文字サイズを選びましょう。';

  @override
  String appearanceFontSizeDefault(int percent) {
    return '$percent%（標準）';
  }

  @override
  String appearanceFontSizeValue(int percent) {
    return '$percent%';
  }

  @override
  String get appearanceFontSizeReset => '標準に戻す';

  @override
  String get appearanceFontSizeSaveFailed => '文字サイズを保存できませんでした。もう一度お試しください。';

  @override
  String get appearanceLanguage => '言語';

  @override
  String get languageSystem => 'システムに従う';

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
  String get storageUsage => 'ストレージ使用量';

  @override
  String get storageAutoDownload => 'メディアを自動ダウンロード';

  @override
  String get storageWifiOnly => 'Wi-Fi のみ';

  @override
  String get storageClearCache => 'キャッシュを削除';

  @override
  String get storageClearCacheConfirmTitle => 'キャッシュを削除しますか？';

  @override
  String get storageClearCacheConfirmBody => 'ローカルに保存されたメッセージと画像のキャッシュが削除されます。必要に応じて再ダウンロードされます。';

  @override
  String get storageClearCacheConfirm => '削除';

  @override
  String get storageCacheCleared => 'キャッシュを削除しました';

  @override
  String get aboutAppVersion => 'アプリのバージョン';

  @override
  String get aboutServerVersion => 'サーバーのバージョン';

  @override
  String get aboutWebsite => 'ウェブサイト';

  @override
  String get aboutReportBug => '不具合を報告';

  @override
  String get aboutReportBugSubtitle => 'VoceChat の改善にご協力ください。';

  @override
  String get loginWelcomeBack => 'ようこそ';

  @override
  String get loginEmail => 'メールアドレス';

  @override
  String get loginEmailRequired => 'メールアドレスを入力してください';

  @override
  String get loginEmailInvalid => '有効なメールアドレスを入力してください';

  @override
  String get loginPassword => 'パスワード';

  @override
  String get loginPasswordRequired => 'パスワードを入力してください';

  @override
  String get loginPasswordTooShort => 'パスワードは6文字以上で入力してください';

  @override
  String get loginForgotPassword => 'パスワードをお忘れですか？';

  @override
  String get loginRememberMe => 'パスワードを保存';

  @override
  String get loginSignIn => 'ログイン';

  @override
  String get loginMagicLink => 'マジックリンクを使用';

  @override
  String get loginPasskey => 'パスキーでログイン';

  @override
  String get loginSwitchServer => 'サーバーを切り替える';

  @override
  String get loginNoAccount => 'アカウントをお持ちでない方は ';

  @override
  String get loginSignUp => '新規登録';

  @override
  String get loginErrorInvalidCredentials => 'メールアドレスまたはパスワードが正しくありません';

  @override
  String get loginErrorAccountFrozen => 'このアカウントは凍結されています。管理者にお問い合わせください。';

  @override
  String get loginErrorNotInvited => '関連するアカウントが見つかりません。管理者に招待リンクを依頼してください。';

  @override
  String get loginErrorMethodNotSupported => 'このログイン方法はサーバーでサポートされていません。';

  @override
  String get loginErrorCannotReachServer => 'サーバーに接続できません。ネットワークまたはサーバーの URL を確認してください。';

  @override
  String get registerTitle => 'アカウントを作成';

  @override
  String get registerHeader => '会話に参加する';

  @override
  String get registerSubtitle => '情報を入力して始めましょう。';

  @override
  String get registerName => '氏名';

  @override
  String get registerNameRequired => '名前を入力してください';

  @override
  String get registerNameTooShort => '名前は2文字以上で入力してください';

  @override
  String get registerEmailRequired => 'メールアドレスを入力してください';

  @override
  String get registerEmailInvalid => '有効なメールアドレスを入力してください';

  @override
  String get registerPasswordRequired => 'パスワードを入力してください';

  @override
  String get registerPasswordTooShort => '6文字以上で入力してください';

  @override
  String get registerConfirmPassword => 'パスワードの確認';

  @override
  String get registerConfirmRequired => 'パスワードを再入力してください';

  @override
  String get registerConfirmMismatch => 'パスワードが一致しません';

  @override
  String get registerCreate => 'アカウントを作成';

  @override
  String get registerMagicLink => '招待リンクを送信する';

  @override
  String get registerEmailFirst => '先にメールアドレスを入力してください';

  @override
  String get registerInvitationSent => '招待リンクを送信しました';

  @override
  String get registerHaveAccount => 'すでにアカウントをお持ちですか？ ';

  @override
  String get registerInviteRequiresEmailConfirmation => 'This server requires email confirmation for invited signups, which isn\'t supported yet. Please ask your admin for help.';

  @override
  String get serverPickerTitle => 'サーバーを選択';

  @override
  String get serverPickerEmptyTitle => 'VoceChat サーバーに接続';

  @override
  String get serverPickerEmptySubtitle => 'サーバーを追加して、チームとのチャットを始めましょう。';

  @override
  String get serverPickerAddFirst => '最初のサーバーを追加';

  @override
  String get serverPickerAdd => 'サーバーを追加';

  @override
  String get serverPickerContinue => '続ける';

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
  String get serverAddTitle => 'サーバーを追加';

  @override
  String get serverUrl => 'サーバー URL';

  @override
  String get serverUrlHint => 'https://chat.example.com';

  @override
  String get serverUrlRequired => 'URL を入力してください';

  @override
  String get serverUrlMustHttps => 'http:// または https:// で始まる必要があります';

  @override
  String get serverTesting => 'テスト中…';

  @override
  String get serverTestConnection => '接続をテスト';

  @override
  String get serverTestSuccess => '接続に成功しました';

  @override
  String get serverTestFailed => 'サーバーに接続できませんでした';

  @override
  String get serverSave => '保存して続ける';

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
  String get chatListSearch => '検索...';

  @override
  String get chatListNewChat => '新規チャット';

  @override
  String get chatListLoading => 'チャットを読み込み中…';

  @override
  String get chatListUpdating => '更新中…';

  @override
  String get chatListEmpty => 'まだ会話がありません';

  @override
  String chatListNoResults(String query) {
    return '「$query」に一致する結果はありません';
  }

  @override
  String get chatListSelectTitle => '会話を選択してください';

  @override
  String get chatListSelectSubtitle => '左のパネルからチャットを選んでメッセージを始めましょう';

  @override
  String get chatListPin => '上部にピン留め';

  @override
  String get chatListUnpin => 'ピン留め解除';

  @override
  String chatListPinFailed(String error) {
    return 'ピン留めに失敗しました：$error';
  }

  @override
  String chatListUnpinFailed(String error) {
    return 'ピン留め解除に失敗しました：$error';
  }

  @override
  String get timeJustNow => 'たった今';

  @override
  String timeMinutesAgo(int count) {
    return '$count 分前';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count 時間前';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count 日前';
  }

  @override
  String get contactsSearch => '検索...';

  @override
  String get contactsAdd => '連絡先を追加';

  @override
  String get contactsLoading => '連絡先を読み込み中…';

  @override
  String get contactsEmpty => '連絡先が見つかりません';

  @override
  String contactsSectionBot(int count) {
    return 'ボット - $count';
  }

  @override
  String contactsSectionContact(int count) {
    return '連絡先 - $count';
  }

  @override
  String get contactsSelectTitle => '連絡先を選択してください';

  @override
  String get contactsSelectSubtitle => 'リストから選択してプロフィールを確認できます';

  @override
  String get contactsMessage => 'メッセージ';

  @override
  String get contactsCall => '通話';

  @override
  String get chatLoadingMessages => 'メッセージを読み込み中…';

  @override
  String get chatStatusOnline => 'オンライン';

  @override
  String get chatStatusOffline => 'オフライン';

  @override
  String get chatGroupIntro => 'コミュニティに自己紹介しましょう！';

  @override
  String get chatEmpty => 'まだメッセージがありません';

  @override
  String chatSendFailed(String error) {
    return '送信に失敗しました：$error';
  }

  @override
  String chatMessagePlaceholderChannel(String name) {
    return '#$name にメッセージを送信';
  }

  @override
  String chatMessagePlaceholderUser(String name) {
    return '$name にメッセージを送信';
  }

  @override
  String get chatPinned => 'ピン留め済み';

  @override
  String get chatUnsupported => '[サポートされていないメッセージ]';

  @override
  String get chatOpenLinkFailed => 'リンクを開けませんでした。再試行するか、リンクをブラウザにコピーしてください。';

  @override
  String get chatMarkdown => 'Markdown';

  @override
  String get chatAttach => '添付';

  @override
  String get chatVoiceMessage => '音声メッセージ';

  @override
  String get chatVideoMessage => '動画メッセージ';

  @override
  String get chatVoiceRecording => '音声メッセージを録音中';

  @override
  String get chatVoiceRecordingCancel => 'キャンセル';

  @override
  String get chatVoiceRecordingSend => '送信';

  @override
  String get chatRecordingPermissionDenied => '権限が拒否されました — システム設定でマイク／カメラのアクセスを許可してください';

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
    return '$name に送信';
  }

  @override
  String get chatDropOverlayHint => 'ここにファイルをドロップして送信';

  @override
  String get chatMessageUnavailable => 'このメッセージは削除されたか、読み込めませんでした。';

  @override
  String get chatEmoji => '絵文字';

  @override
  String chatUserFallback(int uid) {
    return 'ユーザー $uid';
  }

  @override
  String chatGroupFallback(int gid) {
    return 'グループ $gid';
  }

  @override
  String get previewFile => '[ファイル]';

  @override
  String get previewVoice => '[音声]';

  @override
  String get previewArchive => '[アーカイブ]';

  @override
  String get previewImage => '[画像]';

  @override
  String get previewReaction => '[リアクション]';

  @override
  String errorPrefix(String message) {
    return 'エラー：$message';
  }

  @override
  String get errorRequestFailed => 'リクエストに失敗しました';

  @override
  String get authKickedFromOtherDevice => 'ログアウトしました：あなたのアカウントが別のデバイスでログインしました。';

  @override
  String get authAccountDeleted => 'あなたのアカウントは削除されました。';

  @override
  String get authPasswordChanged => 'パスワードが変更されました。再度ログインしてください。';

  @override
  String get authSessionEnded => 'セッションが終了しました。再度ログインしてください。';

  @override
  String get chatListMarkRead => '既読にする';

  @override
  String get chatListMute => 'ミュート';

  @override
  String get chatListUnmute => 'ミュート解除';

  @override
  String get chatListHide => '非表示';

  @override
  String get chatListLeave => 'チャンネルを退出';

  @override
  String get chatListMarkReadDone => '既読にしました';

  @override
  String get chatListMuteDone => 'ミュートしました';

  @override
  String get chatListUnmuteDone => 'ミュートを解除しました';

  @override
  String get chatListHideDone => '非表示にしました';

  @override
  String get chatListLeaveDone => 'チャンネルを退出しました';

  @override
  String chatListLeaveFailed(String error) {
    return '退出に失敗しました：$error';
  }

  @override
  String chatListMuteFailed(String error) {
    return 'ミュートに失敗しました：$error';
  }

  @override
  String get chatListMarkReadFailed => '既読処理に失敗しました';

  @override
  String get createChannelTitle => '新規チャンネル';

  @override
  String get createChannelNameLabel => 'チャンネル名';

  @override
  String get channelPublicLabel => '公開チャンネル';

  @override
  String get createChannelPublicAdminOnly => '公開チャンネルを作成できるのは管理者のみです';

  @override
  String get createChannelSubmit => '作成';

  @override
  String get createChannelNameRequired => 'チャンネル名を入力してください';

  @override
  String get createChannelFailed => 'チャンネルの作成に失敗しました';

  @override
  String get channelSettingsTitle => 'チャンネル設定';

  @override
  String get channelUpdated => 'チャンネルを更新しました';

  @override
  String get avatarUpdated => 'アバターを更新しました';

  @override
  String get channelVisibilityChanged => '公開範囲を変更しました';

  @override
  String get inviteLinkCopied => 'リンクをコピーしました';

  @override
  String get channelOverview => '概要';

  @override
  String get channelNameLabel => '名前';

  @override
  String get channelDescriptionLabel => '説明';

  @override
  String get channelSaveChanges => '変更を保存';

  @override
  String get channelAddMember => 'メンバーを追加';

  @override
  String get channelInviteLinkSection => '招待リンク';

  @override
  String get channelGenerateInviteLink => '招待リンクを生成';

  @override
  String get channelMuteLabel => 'チャンネルをミュート';

  @override
  String get channelLeaveConfirmBody => '本当にこのチャンネルを退出しますか？';

  @override
  String get channelDeleteTitle => 'チャンネルを削除';

  @override
  String get channelDeleteConfirmBody => 'この操作を行うと、全メンバーに対してチャンネルが永久に削除されます。この操作は取り消せません。';

  @override
  String get actionLeave => '退出';

  @override
  String get accountEditNameTitle => '名前を編集';

  @override
  String get accountNameLabel => '名前';

  @override
  String get accountNameUpdated => '名前を更新しました';

  @override
  String get accountChangePasswordTitle => 'パスワードを変更';

  @override
  String get accountCurrentPasswordLabel => '現在のパスワード';

  @override
  String get accountNewPasswordLabel => '新しいパスワード';

  @override
  String get accountPasswordChanged => 'パスワードを変更しました';

  @override
  String get chatActionCopy => 'コピー';

  @override
  String get chatActionForward => '転送';

  @override
  String get chatActionSelect => '選択';

  @override
  String get chatCopiedToClipboard => 'クリップボードにコピーしました';

  @override
  String get chatForwardedMessagePreview => '[転送されたメッセージ]';

  @override
  String get chatAutoDelete1Month => '1か月（30日）';

  @override
  String get chatAutoDeleteWholeChannel => 'チャンネル全体';

  @override
  String get chatAutoDeleteChannelDescription => '設定後に全員が送信した新しいメッセージを指定時間後に削除します。';

  @override
  String get chatAutoDeletePersonalDescription => '自分が送信したメッセージのみ指定時間後に削除します。';

  @override
  String get chatAutoDeletePolicyDescription => 'チャンネルの期限は全員に適用されます。個人設定で自分のメッセージを早く削除できます。既存の期限は変わりません。';

  @override
  String get chatAutoDeleteUnsupported => 'サーバーはこの設定に対応していません。サーバーを更新してください。';

  @override
  String get chatAutoDeleteCheckingSupport => 'サーバーの対応状況を確認中…';

  @override
  String get chatAutoDeleteTitle => 'メッセージの自動削除';

  @override
  String chatExpiresTooltip(String duration) {
    return '送信後 $duration で消えます';
  }

  @override
  String get chatAutoDeleteOff => 'オフ';

  @override
  String get chatAutoDelete5Min => '5分';

  @override
  String get chatAutoDelete10Min => '10分';

  @override
  String get chatAutoDelete1Hour => '1時間';

  @override
  String get chatAutoDelete1Day => '1日';

  @override
  String get chatAutoDelete1Week => '1週間';

  @override
  String get chatAutoDeleteSaved => '保存しました';

  @override
  String get chatAutoDeleteSaveFailed => '保存に失敗しました';

  @override
  String get forwardSheetTitle => '転送先...';

  @override
  String get forwardMessageSent => 'メッセージを転送しました';

  @override
  String forwardFailed(String error) {
    return '転送に失敗しました：$error';
  }

  @override
  String get forwardNoConversations => '会話がありません';

  @override
  String forwardSelectedCount(int count) {
    return '$count 件選択中';
  }

  @override
  String get archiveForwardedLabel => '転送されたメッセージ';

  @override
  String get archiveLoadFailed => '転送メッセージの読み込みに失敗しました';

  @override
  String get archiveTapToView => 'タップして詳細を表示';

  @override
  String archiveViewAll(int count) {
    return '$count 件のメッセージをすべて表示';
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
