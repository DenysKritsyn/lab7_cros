import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:nova_poshta_mail_tracker/data/models/nova_poshta_tracking_document.dart';
import 'package:nova_poshta_mail_tracker/data/models/shipment.dart';

class NovaPoshtaApiException implements Exception {
  final String message;

  const NovaPoshtaApiException(this.message);

  @override
  String toString() => message;
}

// Contract for fetching live parcel tracking data from Nova Poshta REST API.
abstract class NovaPoshtaApiRepository {
  Future<Shipment?> trackShipment({required String ttn, String? phoneNumber});

  Future<List<Shipment>> refreshShipments(List<Shipment> shipments);
}

// Dio-based implementation for Nova Poshta API v2.0 (TrackingDocument).
class DioNovaPoshtaApiRepository implements NovaPoshtaApiRepository {
  DioNovaPoshtaApiRepository({
    Dio? dio,
    this.apiKey = '',
    this.enableLogging = true,
  }) : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://api.novaposhta.ua/v2.0/json/',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              headers: const {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
            ),
          ) {
    if (enableLogging) {
      _dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            debugPrint('[NovaPoshtaAPI] POST ${options.uri}');
            handler.next(options);
          },
          onResponse: (response, handler) {
            debugPrint('[NovaPoshtaAPI] Response ${response.statusCode}');
            handler.next(response);
          },
          onError: (DioException error, handler) {
            debugPrint('[NovaPoshtaAPI] Error: ${error.message}');
            handler.next(error);
          },
        ),
      );
    }
  }

  final Dio _dio;
  final String apiKey;
  final bool enableLogging;

  @override
  Future<Shipment?> trackShipment({
    required String ttn,
    String? phoneNumber,
  }) async {
    final normalizedTtn = ttn.trim();
    final cleanPhone = phoneNumber?.trim();
    final effectivePhone = (cleanPhone != null && cleanPhone.isNotEmpty)
        ? cleanPhone
        : null;

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '',
        data: {
          'apiKey': apiKey,
          'modelName': 'TrackingDocument',
          'calledMethod': 'getStatusDocuments',
          'methodProperties': {
            'Documents': [
              {
                'DocumentNumber': normalizedTtn,
                'Phone': _normalizeApiPhone(effectivePhone),
              },
            ],
          },
        },
      );

      final body = response.data;
      if (body != null && body['success'] == true) {
        final dataList = body['data'] as List<dynamic>? ?? const [];
        if (dataList.isNotEmpty && dataList.first is Map<String, dynamic>) {
          final document = NovaPoshtaTrackingDocument.fromApiJson(
            dataList.first as Map<String, dynamic>,
          );
          if (document.isFound) {
            return document.toShipment(linkedPhone: effectivePhone);
          }
        }
      }
    } on DioException catch (e) {
      final demoMatch = _findInDemoCatalog(normalizedTtn, effectivePhone);
      if (demoMatch != null) return demoMatch;

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NovaPoshtaApiException(
          'Сервіс Нової пошти тимчасово недоступний. Перевірте інтернет-з’єднання.',
        );
      }
      throw const NovaPoshtaApiException(
        'Не вдалося отримати дані відправлення з API Нової пошти.',
      );
    }

    return _findInDemoCatalog(normalizedTtn, effectivePhone);
  }

  @override
  Future<List<Shipment>> refreshShipments(List<Shipment> shipments) async {
    if (shipments.isEmpty) return const [];

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '',
        data: {
          'apiKey': apiKey,
          'modelName': 'TrackingDocument',
          'calledMethod': 'getStatusDocuments',
          'methodProperties': {
            'Documents': shipments
                .map(
                  (shipment) => {
                    'DocumentNumber': shipment.ttn,
                    'Phone': _normalizeApiPhone(shipment.linkedPhone),
                  },
                )
                .toList(),
          },
        },
      );

      final body = response.data;
      if (body == null || body['success'] != true) {
        return shipments;
      }

      final dataList = body['data'] as List<dynamic>? ?? const [];
      final docsByKey = <String, NovaPoshtaTrackingDocument>{};
      for (int i = 0; i < dataList.length && i < shipments.length; i++) {
        final raw = dataList[i];
        if (raw is Map<String, dynamic>) {
          final doc = NovaPoshtaTrackingDocument.fromApiJson(raw);
          if (doc.isFound) {
            docsByKey[shipments[i].id] = doc;
          }
        }
      }

      return shipments.map((existing) {
        final updatedDoc = docsByKey[existing.id];
        if (updatedDoc == null) return existing;
        return updatedDoc.toShipment(
          linkedPhone: existing.linkedPhone,
          existingNote: existing.note,
          existingId: existing.id,
        );
      }).toList();
    } catch (_) {
      return shipments;
    }
  }

  Shipment? _findInDemoCatalog(String normalizedTtn, String? effectivePhone) {
    for (final item in Shipment.hardcodedCatalog) {
      if (item.ttn == normalizedTtn) {
        final phoneKey =
            effectivePhone?.replaceAll(RegExp(r'[\s\-\(\)]'), '') ?? 'nophone';
        return item.copyWith(
          id: 'fav_${normalizedTtn}_$phoneKey',
          linkedPhone: effectivePhone,
          clearLinkedPhone: effectivePhone == null,
        );
      }
    }
    return null;
  }

  String _normalizeApiPhone(String? phone) {
    if (phone == null || phone.trim().isEmpty) return '';
    final digitsOnly = phone.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.startsWith('0') && digitsOnly.length == 10) {
      return '38$digitsOnly';
    }
    return digitsOnly;
  }
}

