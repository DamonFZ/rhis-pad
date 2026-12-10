abstract final class ServerConfig {
  static const defaultBaseUrl = 'http://rhis.damon.com/api/v1';
  static const defaultDeviceName = '门店1号Pad';

  /// 接受完整的 /api/v1 地址；仅输入域名时按契约补全 /api/v1。
  static String normalizeBaseUrl(String rawValue) {
    final value = rawValue.trim();
    if (value.isEmpty) {
      throw const FormatException('请输入服务器地址');
    }

    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasScheme ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      throw const FormatException('请输入有效的 HTTP 或 HTTPS 服务器地址');
    }
    if (uri.hasQuery || uri.hasFragment) {
      throw const FormatException('服务器地址不能包含查询参数或锚点');
    }

    var path = uri.path;
    if (path.isEmpty || path == '/') {
      path = '/api/v1';
    }
    while (path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }

    return uri.replace(path: path, query: null, fragment: null).toString();
  }
}
