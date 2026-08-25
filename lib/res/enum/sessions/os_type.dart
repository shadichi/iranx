enum OsType {
  MAC_OS_X,
  OS_X,
  MACOS,
  WINDOWS_NT,
  WINDOWS,
  ANDROID,
  IPHONE_OS,
  IOS,
  LINUX,
  CR_OS,
  UNKNOWN,
}

OsType convertStringToOsType(String? type) {
  switch (type) {
    case "mac os x":
      return OsType.MAC_OS_X;
    case "os x":
      return OsType.OS_X;
    case "macos":
      return OsType.MACOS;
    case "windows nt":
      return OsType.WINDOWS_NT;
    case "windows":
      return OsType.WINDOWS;
    case "android":
      return OsType.ANDROID;
    case "iphone os":
      return OsType.IPHONE_OS;
    case "ios":
      return OsType.IOS;
    case "linux":
      return OsType.LINUX;
    case "cros":
      return OsType.CR_OS;
    default:
      return OsType.UNKNOWN;
  }
}
