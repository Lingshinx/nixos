{lib, ...}: {
  time.timeZone = lib.mkDefault "Asia/Shanghai";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocales = ["zh_CN.UTF-8/UTF-8"];
}
