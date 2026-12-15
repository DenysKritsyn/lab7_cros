import 'dart:io';

import 'package:dio/dio.dart';
import 'package:nova_poshta_mail_tracker/data/storage/supabase_config.dart';

class CloudStorageException implements Exception {
  final String message;

  const CloudStorageException(this.message);

  @override
  String toString() => message;
}

// Contract for uploading and deleting user media files in cloud storage.
abstract class CloudStorageRepository {
  Future<String> uploadAvatar({
    required String userId,
    required File imageFile,
  });

  Future<void> deleteAvatarByUrl(String publicUrl);
}

// Supabase Storage implementation using REST API via Dio.
class SupabaseStorageRepository implements CloudStorageRepository {
  SupabaseStorageRepository({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: SupabaseConfig.url,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
              headers: {
                'apikey': SupabaseConfig.publishableKey,
                'Authorization': 'Bearer ${SupabaseConfig.publishableKey}',
              },
            ),
          );

  final Dio _dio;

  @override
  Future<String> uploadAvatar({
    required String userId,
    required File imageFile,
  }) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final extension = _extractExtension(imageFile.path);
      final contentType = _mimeTypeForExtension(extension);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final objectPath = '$userId/avatar_$timestamp.$extension';

      await _dio.post<dynamic>(
        '/storage/v1/object/${SupabaseConfig.avatarsBucket}/$objectPath',
        data: Stream.fromIterable([bytes]),
        options: Options(
          headers: {
            Headers.contentTypeHeader: contentType,
            Headers.contentLengthHeader: bytes.length,
            'x-upsert': 'true',
          },
        ),
      );

      return '${SupabaseConfig.url}/storage/v1/object/public/'
          '${SupabaseConfig.avatarsBucket}/$objectPath';
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      if (statusCode == 401 || statusCode == 403) {
        throw const CloudStorageException(
          'Немає прав доступу для завантаження файлу у Supabase Storage.',
        );
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const CloudStorageException(
          'Не вдалося підключитися до хмарного сховища. Перевірте інтернет.',
        );
      }
      throw const CloudStorageException(
        'Не вдалося завантажити фото профілю у хмарне сховище.',
      );
    } catch (_) {
      throw const CloudStorageException(
        'Сталася помилка під час завантаження зображення.',
      );
    }
  }

  @override
  Future<void> deleteAvatarByUrl(String publicUrl) async {
    const publicPrefix =
        '${SupabaseConfig.url}/storage/v1/object/public/${SupabaseConfig.avatarsBucket}/';
    if (!publicUrl.startsWith(publicPrefix)) return;

    final objectPath = publicUrl.substring(publicPrefix.length);
    if (objectPath.isEmpty) return;

    try {
      await _dio.delete<dynamic>(
        '/storage/v1/object/${SupabaseConfig.avatarsBucket}/$objectPath',
      );
    } catch (_) {
      // Deletion of old avatar is best-effort.
    }
  }

  String _extractExtension(String filePath) {
    final segments = filePath.toLowerCase().split('.');
    if (segments.length < 2) return 'jpg';
    final ext = segments.last;
    switch (ext) {
      case 'png':
      case 'webp':
      case 'jpeg':
      case 'jpg':
        return ext == 'jpeg' ? 'jpg' : ext;
      default:
        return 'jpg';
    }
  }

  String _mimeTypeForExtension(String ext) {
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }
}

