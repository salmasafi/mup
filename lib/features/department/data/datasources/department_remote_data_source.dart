import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../models/department_model.dart';

abstract class DepartmentRemoteDataSource {
  Future<List<DepartmentModel>> getDepartments();
}

@LazySingleton(as: DepartmentRemoteDataSource)
class DepartmentRemoteDataSourceImpl implements DepartmentRemoteDataSource {
  final Dio client;

  DepartmentRemoteDataSourceImpl(this.client);

  @override
  Future<List<DepartmentModel>> getDepartments() async {
    try {
      final response = await client.get('/departments');

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        List<dynamic> list = [];

        // Handle different response formats
        if (data is Map) {
          // Try to extract list from common keys
          if (data['data'] != null && data['data'] is List) {
            list = data['data'];
          } else if (data['departments'] != null && data['departments'] is List) {
            list = data['departments'];
          } else if (data['results'] != null && data['results'] is List) {
            list = data['results'];
          } else {
            // If the map itself contains the department data directly
            // Convert the map values to a list if they look like department objects
            final values = data.values.where((v) => v is Map<String, dynamic>).toList();
            if (values.isNotEmpty) {
              list = values;
            } else {
              throw ServerFailure('Invalid response format: Expected list of departments');
            }
          }
        } else if (data is List) {
          list = data;
        } else {
          throw ServerFailure('Invalid response format: Expected List or Map with data');
        }

        return list
            .map((e) => DepartmentModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerFailure(
          'Failed to load departments: ${response.statusMessage ?? 'Unknown error'}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final message =
            e.response?.data?['message'] ??
            e.response?.statusMessage ??
            'Server error occurred';
        throw ServerFailure('Failed to load departments: $message');
      } else {
        throw ServerFailure(
          e.message ?? 'Network error: Unable to connect to server',
        );
      }
    } catch (e) {
      throw ServerFailure('Unexpected error: ${e.toString()}');
    }
  }
}
