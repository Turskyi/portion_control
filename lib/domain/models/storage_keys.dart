enum StorageKeys {
  email('email'),
  languageIsoCode('language_iso_code'),
  isLocalStorageNoticeDismissed('is_local_storage_notice_dismissed');

  const StorageKeys(this.key);

  final String key;
}
