import 'dart:convert';
import 'package:http/http.dart' as http;

// 1. Importe o novo modelo de dados
import '../models/translate_model.dart';

class HomeService {
  // Singleton para garantir uma única instância do serviço
  HomeService._privateConstructor();
  static final HomeService _instance = HomeService._privateConstructor();
  static HomeService get instance => _instance;

  /// Envia um texto para tradução e retorna um objeto [TranslationResult].
  Future<TranslationResult> translateText({
    required String text,
    required String language,
  }) async {
    // Endereço do servidor local para o emulador Android
    const String serverUrl = 'https://euspiko-qud.tunnerse.com/translate';
    final url = Uri.parse(serverUrl);

    final headers = {'Content-Type': 'application/json; charset=UTF-8'};
    final body = jsonEncode({'text': text, 'language': language});

    try {
      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responseBody = jsonDecode(utf8.decode(response.bodyBytes));
        
        // Valida a estrutura da resposta da API antes de processar
        if (responseBody is Map<String, dynamic> &&
            responseBody['data']?['translated'] is Map<String, dynamic>) {
          
          final translatedJson = responseBody['data']['translated'] as Map<String, dynamic>;
          
          // 2. Usa o factory do modelo para criar e retornar o objeto
          return TranslationResult.fromJson(translatedJson);
        } else {
          // Lança um erro se a estrutura do JSON for inesperada
          throw Exception('Resposta da API em formato inválido.');
        }
      } else {
        // Lança um erro para falhas de HTTP (ex: 404, 500)
        throw Exception('Falha ao traduzir o texto. Status: ${response.statusCode}');
      }
    } catch (e) {
      // Captura erros de conexão ou outros problemas
      throw Exception('Não foi possível conectar ao servidor.');
    }
  }
}