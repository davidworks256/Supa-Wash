// Tiny static file server for `flutter build web` output with the COOP/COEP
// headers Chrome needs for shared-memory runtimes, mirroring
// `flutter run -d chrome --web-server`. Usage:
//   dart run tool/flutter_web_server.dart <port> <directory>
import 'dart:io';

Future<void> main(List<String> args) async {
  final port = int.parse(args.isNotEmpty ? args[0] : '8765');
  final root = Directory(args.length > 1 ? args[1] : 'build/web');
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stderr.writeln('Serving ${root.absolute.path} on http://127.0.0.1:$port');
  await for (final request in server) {
    var path = Uri.decodeComponent(request.uri.path);
    if (path.endsWith('/')) path += 'index.html';
    final file = File('${root.path}${path.replaceAll('/', Platform.pathSeparator)}');
    if (!file.existsSync()) {
      request.response
        ..statusCode = HttpStatus.notFound
        ..close();
      continue;
    }
    request.response.headers
      ..set('cross-origin-opener-policy', 'same-origin')
      ..set('cross-origin-embedder-policy', 'require-corp')
      ..set('cache-control', 'no-store')
      ..contentType = _mimeOf(path);
    await request.response.addStream(file.openRead());
    await request.response.close();
  }
}

ContentType _mimeOf(String path) {
  if (path.endsWith('.html')) return ContentType('text', 'html', charset: 'utf-8');
  if (path.endsWith('.js')) return ContentType('text', 'javascript', charset: 'utf-8');
  if (path.endsWith('.css')) return ContentType('text', 'css', charset: 'utf-8');
  if (path.endsWith('.json') || path.endsWith('.mjs')) {
    return ContentType('application', path.endsWith('.mjs') ? 'javascript' : 'json', charset: 'utf-8');
  }
  if (path.endsWith('.png')) return ContentType('image', 'png');
  if (path.endsWith('.jpg') || path.endsWith('.jpeg')) return ContentType('image', 'jpeg');
  if (path.endsWith('.svg')) return ContentType('image', 'svg+xml');
  if (path.endsWith('.woff2')) return ContentType('font', 'woff2');
  if (path.endsWith('.ttf')) return ContentType('font', 'ttf');
  if (path.endsWith('.wasm')) return ContentType('application', 'wasm');
  return ContentType('application', 'octet-stream');
}
