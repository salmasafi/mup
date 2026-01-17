import 'dart:io';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../models/ticket_model.dart'; // Corrected import
import '../../../../core/services/download_service.dart'; // Added DownloadService import

abstract class TicketRemoteDataSource {
  Future<List<TicketModel>> getTickets(String filterType);
  Future<void> createTicket(Map<String, dynamic> data, List<File>? files);
  Future<void> updateTicket(
    int id,
    Map<String, dynamic> data,
    List<File>? files,
  );
  Future<void> deleteTicket(int id);
  Future<void> addComment(String ticketId, String comment);
  Future<void> updateComment(int commentId, String comment);
  Future<void> deleteComment(int commentId);
  Future<void> deleteAttachment(int attachmentId);
  Future<String> downloadAttachment(String fileUrl, String fileName);
}

@LazySingleton(as: TicketRemoteDataSource)
class TicketRemoteDataSourceImpl implements TicketRemoteDataSource {
  final Dio client;

  TicketRemoteDataSourceImpl(this.client);

  @override
  Future<List<TicketModel>> getTickets(String filterType) async {
    try {
      const endpoint = '/tickets';

      final response = await client.get(endpoint);

      if (response.statusCode == 200) {
        final jsonData = response.data;
        List<dynamic> ticketsJson = [];
        if (jsonData is Map &&
            jsonData['data'] != null &&
            jsonData['data']['tickets'] != null) {
          ticketsJson = jsonData['data']['tickets'];
        } else if (jsonData is Map && jsonData['tickets'] != null) {
          ticketsJson = jsonData['tickets'];
        } else if (jsonData is List) {
          ticketsJson = jsonData;
        }

        return ticketsJson.map((e) => TicketModel.fromJson(e)).toList();
      } else {
        throw ServerFailure('Failed to load tickets');
      }
    } on DioException catch (e) {
      throw ServerFailure(e.message ?? 'Unknown Dio Error');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> createTicket(
    Map<String, dynamic> data,
    List<File>? files,
  ) async {
    try {
      if (files != null && files.isNotEmpty) {
        final formData = FormData();
        // Manual fields
        data.forEach((key, value) {
          if (value != null)
            formData.fields.add(MapEntry(key, value.toString()));
        });
        // Files
        for (var file in files) {
          formData.files.add(
            MapEntry('attachments', await MultipartFile.fromFile(file.path)),
          );
        }
        await client.post('/tickets', data: formData);
      } else {
        // Fallback to JSON for text-only requests (Fixes 'title empty' backend error)
        try {
          // Debug logging
          String debugData = data.entries
              .map((e) => '${e.key}: ${e.value}')
              .join(', ');
          print('[TicketDebug] Sending JSON: {$debugData}');
        } catch (_) {}

        await client.post('/tickets', data: data);
      }
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> updateTicket(
    int id,
    Map<String, dynamic> data,
    List<File>? files,
  ) async {
    try {
      if (files != null && files.isNotEmpty) {
        final formData = FormData();
        // Manual fields
        data.forEach((key, value) {
          if (value != null)
            formData.fields.add(MapEntry(key, value.toString()));
        });
        // Files
        for (var file in files) {
          formData.files.add(
            MapEntry('attachments', await MultipartFile.fromFile(file.path)),
          );
        }
        await client.put('/tickets/$id', data: formData);
      } else {
        // Fallback to JSON for text-only requests
        await client.put('/tickets/$id', data: data);
      }
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> deleteTicket(int id) async {
    try {
      await client.delete('/tickets/$id');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> addComment(String ticketId, String comment) async {
    try {
      await client.post(
        '/tickets/$ticketId/comments',
        data: {'comment': comment},
      );
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> updateComment(int commentId, String comment) async {
    try {
      await client.put(
        '/tickets/comments/$commentId',
        data: {'comment': comment},
      );
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> deleteComment(int commentId) async {
    try {
      await client.delete('/tickets/comments/$commentId');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> deleteAttachment(int attachmentId) async {
    try {
      await client.delete('/tickets/attachments/$attachmentId');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<String> downloadAttachment(String fileUrl, String fileName) async {
    try {
      final path = await DownloadService.downloadFile(
        url: fileUrl,
        fileName: fileName,
      );
      if (path == null) throw ServerFailure('Failed to get save path');
      return path;
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}
