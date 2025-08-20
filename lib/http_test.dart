import 'package:http/http.dart' as http;

void testHttp() {
  final url = Uri.parse('https://example.com');
  http.get(url).then((response) {
    print('Status: ${response.statusCode}');
  });
}
